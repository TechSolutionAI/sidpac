function [u,t,pf,f,M,ph,pwr,ph0] = mkmsswp(amp,fmin,fmax,dt,T,m,f,pwr,ph0)
%
%  MKMSSWP  Creates orthogonal multi-sine inputs with minimized relative peak factor.
%
%  Usage: [u,t,pf,f,M,ph,pwr,ph0] = mkmsswp(amp,fmin,fmax,dt,T,m,f,pwr,ph0);
%
%  Description:
%
%    Generates m orthogonal multi-sine sweeps of time 
%    length T with sample rate dt, by combining 
%    equally-spaced frequencies between fmin and fmax 
%    in Hz, using a power spectrum defined by pwr.  
%    Frequencies for each input can be supplied in the 
%    corresponding columns of f.  Otherwise, the frequencies 
%    are assigned sequentially to each input and the number 
%    of harmonic components is maximized.  The 
%    frequencies then depend on the maneuver time T, the 
%    number of inputs m, and the selected frequency band [fmin,fmax].  
%
%    WARNING: If the frequencies are not specified by f,
%    the number of frequencies will be maximized.  For  
%    large T, the frequency resolution will be fine (f=1/T), 
%    so that a given frequency band [fmin,fmax] can involve a 
%    large number of frequencies.  This can result in
%    extremely long run times for the peak factor optimization.  
%
%    The orthogonal multi-sine sweeps are output in the columns of u.
%    Each sweep has minimized relative peak factor for a given spectrum, 
%    defined by the frequencies in the corresponding column of f 
%    and the power fractions in the corresponding column of pwr.
%    Relative peak factor is computed as:
%
%        pf = (max(u)-min(u))/(2*sqrt(2)*rms(u))
%
%    M is a vector containing the number of frequencies 
%    in each input, and ph is a matrix of the phase 
%    shifts, optimized for minimum peak factors and 
%    shifted so that the inputs begin and end at zero.  
%    If amp is a scalar, all m signals have that amplitude; 
%    otherwise, each element of amp specifies the amplitude
%    of the corresponding column of u.  
%    Inputs m, f, pwr, and ph0 are optional.  
%
%  References:
%
%    Morelli, E.A., "Multiple Input Design for Real-Time 
%    Parameter Estimation in the Frequency Domain," 
%    Paper REG-360, 13th IFAC Symposium on System 
%    Identification, Rotterdam, The Netherlands, August 2003.
%
%    Morelli, E.A.  "Flight Test Experiment Design for Characterizing 
%    Stability and Control of Hypersonic Vehicles," AIAA-2008-1682, 
%    U.S. Air Force T&E Days, Los Angeles, CA, February 2008.  
%
%  Input:
%
%     amp = amplitude(s).
%    fmin = minimum frequency, Hz.
%    fmax = maximum frequency, Hz.
%      dt = sampling interval, s.
%       T = time length, s.
%       m = number of signals to generate (optional, default = 1).
%       f = matrix with columns containing frequencies for each input, Hz 
%           (optional, default = maximum frequency resolution).  
%     pwr = matrix with columns defining power spectrum for each input.  
%           The sum of the elements in each column of pwr must equal 1.  
%           (optional, default = flat power spectrum).  
%     ph0 = initial phase angles of harmonic components, rad (optional, default = random).
%
%  Output:
%
%       u = orthogonal optimized multi-sine sweep(s). 
%       t = time vector.
%      pf = relative peak factor(s).
%       f = frequencies of harmonic components, Hz.
%       M = number of harmonic components for each column of u.  
%      ph = phase angles of harmonic components, rad.
%     pwr = matrix with columns defining power spectrum for each input.  
%           The sum of the elements in each column of pwr must equal 1.  
%     ph0 = initial phase angles of harmonic components, rad.
%

%
%    Calls:
%      pf_cost.m
%      peakfactor.m
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Nov 2002 - Created and debugged, EAM.
%      18 Mar 2003 - Incorporated peakfactor.m, made resulting
%                    inputs orthogonal in time and frequency domains,
%                    added peak factor optimization loop, 
%                    interleaved frequencies for multiple inputs, EAM.
%      27 Mar 2003 - Added fu input for arbitrary frequency selection, EAM.
%      25 May 2004 - Added arbitrary power spectrum capability, EAM.
%      06 Feb 2007 - Updated comments, adding warning, EAM.
%      03 Jan 2008 - Changed initial assignment of phase angle to random, 
%                    added ph0 to input and output list, 
%                    added pwr to the output list, EAM.
%      16 Jan 2008 - Changed from using cosine to sine, EAM.
%      15 Jul 2009 - Corrected ph0 input error for multiple input design, EAM.
%      03 Oct 2017 - Changed fu to f for consistency, EAM.
%
%  Copyright (C) Eugene A. Morelli
%
%  This software and/or technical data carry no warranty 
%  of any kind, either expressed, implied, or statutory. 
%
%  Please email bug reports or suggestions for improvements to:
%
%      e.a.morelli@nasa.gov
%
t=[0:dt:T]';
npts=length(t);
if nargin < 6 || isempty('m')
  m=1;
else
  m=round(m);
end
if length(amp)~=m
  amp=amp(1)*ones(m,1);
end
u=zeros(npts,m);
%
%  Find appropriate harmonics and phase angles.
%
if fmax<=fmin
  error('Illegal frequency bounds')
end
%
%  Enforce limits on fmin and fmax, according to the 
%  characteristics of the data.  Minimum frequency 
%  corresponds to a period of half the maneuver length.  
%
fmin=max(fmin,2/T);
fmax=min(fmax,1/(2*dt));
%
%  The frequencies must be based on a fundamental period
%  of length T.  The last point in the time history  
%  is a repeat of the first point, but this is 
%  not a problem, because the inputs begin and end at 
%  zero, using harmonic frequencies.  
%
%  Round off the minimum and maximum frequency so 
%  that all of the requested frequency band is covered. 
%
fmin=fix(fmin/(1/T))*(1/T);
fmax=ceil(fmax/(1/T))*(1/T);
if nargin < 7 || isempty(f)
  fo=[fmin:1/T:fmax]';
  nf=length(fo);
%
%  Interleave the harmonic frequencies 
%  assigned to the inputs, so that
%  each input will have an evenly 
%  distributed mix of frequencies 
%  across the frequency band [fmin,fmax].
%
  findx=[1:nf]';
  fo=fo(findx);
  Mo=length(fo);
  f=zeros(Mo,m);
  M=zeros(m,1);
  for j=1:m,
%
%  Take every mth frequency from fo 
%  for the jth input.  Vector fij 
%  keeps track of the indices.  
%
    fvec=fo(j:m:nf);
%
%  Put the frequencies in order.  This 
%  gives a better initial condition for 
%  the phase optimization below.  
%
    [fvec,ivec]=sort(fvec);
    M(j)=length(fvec);
    f([1:M(j)],j)=fvec;
  end
else
  if m==1
    f=cvec(f);
  end
  nfrows=size(f,1);
  for j=1:m,
%
%  Count only non-zero frequencies, 
%  and get rid of any zeros not at the
%  end of the list.
%
    nzindx=find(f(:,j)~=0);
    M(j)=length(nzindx);
    f([1:M(j)],j)=f(nzindx,j);
    if M(j) < nfrows
      f([M(j)+1:nfrows],j)=zeros(nfrows-M(j),1);
    end
  end
end
%
%  Use flat power spectrum by default.
%
Mmax=max(M);
if nargin < 8 || isempty(pwr) 
  pwr=zeros(Mmax,m);
  for j=1:m,
    pwr([1:M(j)],j)=ones(M(j),1)/M(j);
  end
else
  if size(pwr,1)~=Mmax
    error('Input size mismatch for f and pwr')
  end
%
%  If the number of columns in pwr 
%  is not correct, make the power 
%  distribution the same for all m 
%  composite inputs.
%
  if size(pwr,2)~=m
    pwr=pwr(:,1)*ones(1,m);
  end
end
%
%  Initial phase angles.
%
pf=zeros(m,1);
ph=zeros(Mmax,m);
%
%  If initial phase angles ph0 are not input,
%  assign the initial phase angles from random samples 
%  of a uniform distribution on the interval [-pi,pi] rad.
%
if nargin < 9 || isempty(ph0)
  ph0=(2*rand(Mmax,m)-ones(Mmax,m))*pi;
else
  if sum(size(ph)==size(ph0)) < 2
    error('Input size mismatch for f and ph0')
  end
end
%
%  Optimization loop for each input.
%
for j=1:m,
  fvec=f([1:M(j)],j);
  w=2*pi*fvec;
%
%  Old phase angle initialization using Schroeder phases.
%
%  Use an expression that allows arbitrary
%  frequencies.  The variable tnm1 denotes 
%  the time at step (n-1).  The expression 
%  for tnm1 is Eq. (5) in Schroeder's paper.  
%
%  for n=2:M(j),
%    tnm1=T*sum(pwr([1:n-1],j));
%    phvec(n)=phvec(n-1) - 2*pi*(f(n,j)-f(n-1,j))*tnm1;
%
%    phvec(n)=phvec(1)-pi*n*n/M(j);
%    phvec(n)=pi*n*n/(2*M(j));
%
%  end
%
%  Initial phase angles using random phases.
%
  phvec=ph0([1:M(j)],j);
%
%  Power spectrum.
%
  pvec=pwr([1:M(j)],j);
%
%  Optimize the phase angles for minimum 
%  peak factor, then adjust the phase angles
%  so that the endpoints are zero.  End 
%  the iteration when all peak factors 
%  are below pfgoal or after nloops iterations.  
%
  nloops=50;
  pfgoal=1.01;
  pf(j)=pf_cost(phvec,fvec,pvec,t);
%
%  Phase optimization loop.
%
  fprintf('\n\n Starting phase optimization for input number %i ...\n\n',j),
  pause(0.5),
  for k=1:nloops,
%
%  Stop the iterations if the peak factor 
%  goes to pfgoal or lower.  
%
    if pf(j) > pfgoal
%
%  Minimize the peak factor using the 
%  simplex (Nelder-Mead) method for this 
%  nonlinear optimization problem.  
%
      [phopt,pfopt]=fminsearch('pf_cost',phvec,[],fvec,pvec,t);
      pfopt,
      phvec=phopt;
%
%  Find phase offset for a zero initial condition.
%  Variable delt is the resolution for the time shift.
%
      phoff=zeros(M(j),1);
      delt=0.0001*ones(M(j),1);
%
%  Find the sign of the initial point without phase shift.
%
      uisgn=sign(sum(sqrt(pvec).*sin(phvec)));
%
%  Increment phase shift until a sign change occurs.
%  Use the frequency vector to implement the 
%  phase shift for each component, so that 
%  the shifting is really a translation along
%  the time axis until a zero crossing is found.
%  If the phase is shifted directly by a 
%  constant offset for each component,  
%  this corresponds to a different time shift 
%  for each component, because each component 
%  has a different frequency.  
%
      while sign(sum(sqrt(pvec).*sin(phvec+phoff)))==uisgn
        phoff=phoff+delt.*w;
      end
%
%  Adjust component phases for zero initial condition.
%
      phvec=phvec+phoff;
%
%  Compute the peak factors.
%
      pf(j)=pf_cost(phvec,fvec,pvec,t);
    end
  end
%
%  Put the final phase shifts in the interval [-pi,pi].
%
  phvec=phvec-2*pi*fix(phvec./(2*pi));
  for k=1:M(j),
    if abs(phvec(k))>pi
      phvec(k)=phvec(k)-sign(phvec(k))*2*pi;
    end
  end
%
%  Record the final phase shifts.
%
  ph([1:M(j)],j)=phvec;
%
%  Compute the composite signal.  
%
  for k=1:M(j),
    u(:,j)=u(:,j)+sqrt(pvec(k))*sin(w(k)*t+phvec(k));
  end
%
%  Scale the result using the input amp.  
%
  u(:,j)=amp(j)*u(:,j);
%
%  Compute the peak factor.
%
  pf(j)=peakfactor(u(:,j));
end
%
%  Get rid of unnecessary values in 
%  the f and ph arrays.  
%
f=f([1:Mmax],:);
ph=ph([1:Mmax],:);
return
