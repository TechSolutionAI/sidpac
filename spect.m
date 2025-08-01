function [S,f,Y,ff,wdw] = spect(y,t,fmin,fmax,navg,ldw,lplot)
%
%  SPECT  Computes auto spectral density estimates for measured time series.  
%
%  Usage: [S,f,Y,ff,wdw] = spect(y,t,fmin,fmax,navg,ldw,lplot);
%
%  Description:
%
%    Estimates the one-sided auto spectral density 
%    and the two-sided discrete Fourier transform
%    using data windowing in the time domain to 
%    reduce leakage, and bin summing in the frequency domain to 
%    reduce random error.  The Fourier transform Y is computed 
%    on the finest possible frequency grid (df = 1/T, where T
%    is the data record length), then navg values are summed to 
%    compute each spectral density estimate at the midpoint
%    of the summed frequencies.  Accordingly, more averages 
%    (higher integer values of navg) corresponds to a larger
%    window and coarser frequency resolution.  The variance 
%    of the spectral density estimates = (1/navg)*100 percent
%    of the spectral density estimates.  Inputs navg and lplot  
%    are optional.  The defaults give windowed spectral density 
%    estimates with a frequency resolution of 5/T and variance 
%    equal to 20 percent of the estimated spectral densities, 
%    with the plot included.  
%
%  Input:
%    
%       y = matrix of time series column vectors.
%       t = time vector.
%    fmin = minimum frequency, Hz.
%    fmax = maximum frequency, Hz.
%    navg = number of averages in the frequency domain.  
%     ldw = data windowing flag:
%           = 1 for data windowing (default).
%           = 0 to omit the data windowing. 
%   lplot = plot flag:
%           = 1 for auto spectral density plot (default).
%           = 0 to skip the plot. 
%
%  Output:
%
%       S = auto spectral density.
%       f = vector of frequencies for S, Hz.
%       Y = discrete Fourier transform of y on a fine frequency grid.  
%      ff = fine grid vector of frequencies corresponding to the elements of Y, Hz.
%     wdw = time-domain windowing function.
%

%
%    Calls:
%      cvec.m
%      czts.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 Oct 2004 - Created and debugged, EAM.
%      11 Nov 2004 - Modified inputs, EAM.
%      03 Oct 2005 - Corrected frequency vector endpoint treatment, EAM.
%      02 Nov 2006 - Corrected frequency bin summing, EAM.
%      13 Feb 2007 - Replaced w input with fmin and fmax, EAM.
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
[npts,n]=size(y);
%
%  Time vector information used for frequency scaling.
%
t=cvec(t);
npts=length(t);
dt=t(2)-t(1);
fs=1/dt;
T=t(npts)-t(1);
%
%  Turn on plotting when the plotting flag is not specified.
%
if nargin < 7 || isempty(lplot)
  lplot=1;
end
%
%  Include data windowing when the 
%  data windowing flag is not specified.
%
if nargin < 6 || isempty(ldw)
  ldw=1;
end
%
%  Use 5 averages when the number of 
%  averages navg is not specified.
%
if nargin < 5 || isempty(navg)
  navg=5;
end
if any(size(navg)~=1)
  error('Input navg must be a scalar')
end
%
%  Make the number of averages odd, 
%  to keep the bin summing code simple.  
%
if mod(navg,2)==0
  navg=navg+1;
end
%
%  Set up the fine grid frequency vector.
%
f1=max(0,fmin);
f2=min(fs/2,fmax);
dff=1/T;
ff=[f1:dff:f2]';
wf=2*pi*ff;
%
%  Generate the frequency vector 
%  for the spectral estimates.
%
df=navg/T;
f=[f1:df:f2]';
nf=length(f);
w=2*pi*f;
%
%  Window the data in the time domain 
%  to mitigate leakage. 
%
if ldw==1
%
%  Hanning window.
%
  wdw=0.5*(ones(npts,1)-cos(2*pi*[0:1:npts-1]'/(npts-1)));
%
%  Bartlett window.
%
%   wdw=ones(npts,1)-abs(([0:1:npts-1]'-(npts/2)*ones(npts,1))/(npts/2));
else
%
%  No data windowing.  
%
  wdw=ones(npts,1);
end
wss=wdw'*wdw;
%
%  If lower limit of the frequency range 
%  is not zero, extend the fine grid 
%  frequency vector, to get full accuracy 
%  at the endpoint frequency f1.  
%
if f1 > 0
  ff=[f1-fix(navg/2)*dff:dff:f2]';
end
%
%  Similarly for the upper limit of the 
%  frequency range f2.  
%
if f2 < fs/2
  ff=[min(ff):dff:f2+fix(navg/2)*dff]';
end
M=length(ff);
%
%  Complex step for the chirp z-transform.
%
jay=sqrt(-1);
W=exp(-jay*2*pi*dff*dt);
%
%  Stay on the unit circle in the z-plane,
%  and start at the initial frequency.  
%
A=1*exp(jay*2*pi*min(ff)*dt);
%
%  Compute the chirp z-transform 
%  for the fine frequency grid.
%
Y=czts(y.*wdw(:,ones(1,n)),M,W,A);
%
%  Compute the raw two-sided auto spectral 
%  density estimates.  Include the normalization 
%  to enforce Parceval's theorem.  
%
Sf=dt*(Y.*conj(Y))*dff;
%
%  Get rid of very small imaginary parts, 
%  due to round-off error.  
%
Sf=real(Sf);
%
%  Sum the raw spectral estimates over navg
%  values.  This reduces the variance of the 
%  spectral estimates by a factor of 1/navg.  
%  The resulting frequency spacing is df.
%  Conversion from two-sided to one-sided 
%  spectral density is also done here.    
%
S=zeros(nf,n);
%
%  Adjust the limits for the sums, 
%  depending on whether or not the 
%  frequency vector f includes the
%  special endpoint frequencies at  
%  0 Hz and fs/2 Hz.  
%
%  If the endpoints are either 0 Hz or  
%  fs/2 Hz, then the two-sided 
%  spectral density need not be doubled, 
%  and only values at frequencies on 
%  one side are available for summing.
%
dj=fix(navg/2);
if f1==0
  jl=navg+1;
  i=2;
  S(1,:)=sum(Sf([1:1+dj],:));
else
  jl=dj+1;
  i=1;
end
if f2==fs/2
  ju=M-navg;
  S(nf,:)=sum(Sf([M-dj:M],:));
else
  ju=M-dj;
end
%
%  Averaging for spectral estimation is a 
%  sum over the fine grid frequency points.
%
for j=jl:navg:ju
  S(i,:)=2*sum(Sf([j-dj:j+dj],:));
  i=i+1;
end
%
%  Scale the spectral estimates using wss so that the sum of the
%  S values equals the mean square value of the time function.
%
S=S/wss;
%
%  Print out the variance accuracy.
%
fprintf('\n\n Variance of the spectral estimates = %5.1f percent \n\n',100/navg)
%
%  Optional auto spectral density plot.
%
if lplot==1
  plot(f,S);
  xlabel('frequency  (Hz)');
  title('Auto Spectral Density');
end
return
