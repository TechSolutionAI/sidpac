function [y,num,den,p,crb,s2,zr,yr,xr,f] = mfest(u,z,t,nord,dord,w)
%
%  MFEST  Transfer function parameter estimation using Fourier modulating functions. 
%
%  Usage: [y,num,den,p,crb,s2,zr,yr,xr,f] = mfest(u,z,t,nord,dord,w);
%
%  Description:
%
%    Estimates the parameters for a constant coefficient 
%    single-input, single-output (SISO) transfer function
%    model with numerator order nord and denominator order dord.
%    The parameter estimation uses equation-error based on 
%    Fourier modulating function equations for the frequencies in w.  
%
%  Input:
%    
%       u = measured input time series.
%       z = measured output time series.
%       t = time vector, s.
%    nord = transfer function model numerator order.
%    dord = transfer function model denominator order.
%       w = frequency vector, rad/s.
%
%  Output:
%
%       y = model output time series.
%     num = vector of numerator parameter estimates in descending order.
%     den = vector of denominator parameter estimates in descending order.
%       p = vector of parameter estimates.
%     crb = estimated parameter covariance matrix.
%      s2 = equation-error model fit error variance estimate.
%      zr = complex dependent variable vector for the equation-error regression.
%      zr = complex model output vector for the equation-error regression.
%      xr = complex regressor matrix for the equation-error regression.
%       f = frequency vector, Hz.
%

%
%    Calls:
%      cvec.m
%      fmfmod.m
%      lesq.m
%      tfsim.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Mar 2018 - Created and debugged, EAM.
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
u=cvec(u);
z=cvec(z);
t=cvec(t);
w=cvec(w);
f=w/(2*pi);
%
%  Define constants.
%
nw=length(w);
n=dord;
% npts=length(t);
% T=max(T);
% fu=min(abs(fu),1/(2*dt));
% fl=min(max(1/T,fl),fu);
% df=1/T;
% %
% %  Determine the number of frequency equations necessary
% %  for the requested frequency band.
% %
% nf=ceil((fu-fl)/df)+1;
% %
% %  The quantity [fl,fl+(nf-1)*df] corresponds to 
% %  the deterministic signal frequency band.  The number of 
% %  modulating functions must be extended by dord to 
% %  accomodate the operations involved when assembling the 
% %  modulated equations.  All frequency domain points are
% %  concentrated in the frequency band from fl Hz to the 
% %  computed cutoff frequency, fl+(nf-1)*df Hz.
% %
% nf=nf + dord;
% %
% %  Variable frf is the frequency reduction factor for the zoom transform.
% %  The frequency resolution, fz, is increased from 1/T by the factor frf.
% %  Determine the largest frf possible for the requested
% %  ndf and frequency band.
% %
% % frf=1;
% % while (fo/frf)*(ndf-1) >= (fu-fl),
% %   frf=frf+1;
% % end
% % frf=frf-1;
% %
% %  Compute the zoom Fourier transform resolving frequency.
% %
% % fr=fo/frf;
% % wr=2*pi*fr;
% %
% %  The quantity [fl,fl+(ndf-1)*fr] corresponds to 
% %  the deterministic signal frequency band.  The number of 
% %  modulating functions must be extended by dord*frf to 
% %  accomodate the operations involved when assembling the 
% %  modulated equations.  All frequency domain points are
% %  concentrated in the frequency band from fl Hz to the 
% %  computed cutoff frequency, fl+(ndf-1)*fz Hz.
% %
% % nm=ndf + dord*frf;
% %
% %  Adjust the requested bandwidth to account for the
% %  extra discrete frequency equations needed for the modulations.
% %
% % f1=fl;
% % f2=fl+(nm-1)*fr;
% % f=f1*ones(nm,1) + fr*[0:1:(nm-1)]';
% f=[fl:df:(nf-1)*df]';
% w=2*pi*f;
% %
% %  Apply the zoom Fourier transform to the input and output data.
% %
% U=(1/npts)*fint(u,t,w);
% Z=(1/npts)*fint(z,t,w);
%
%  Do the required modulations and arrange the data
%  for equation-error complex least squares estimation.
%  The (-1)^i factor comes from integration by parts. 
%
U=zeros(nw,nord+1);
Z=zeros(nw,dord+1);
for i=0:nord,
  U(:,i+1) = fmfmod(u,t,n,i,w)*(-1)^i;
end
for i=0:dord,
  Z(:,i+1) = fmfmod(z,t,n,i,w)*(-1)^i;
end
zr=Z(:,1);
xr=[U,-Z(:,[2:end])];
%
%  Least squares solution, including the parameter covariance 
%  matrix, cvar, and the model error variance estimate, s2.
%
[yr,p,crb,s2]=lesq(xr,zr);
%
%  Unscramble the parameter vector.
%
np=length(p);
num=p(1:nord+1)';
num=num(length(num):-1:1);
den=[1,p(nord+2:np)'];
den=den(length(den):-1:1);
%
%  Time domain simulated output.
%
y=tfsim(num,den,0,u,t);
return
