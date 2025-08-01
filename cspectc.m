function [Syu,f,Y,U,wdw,data] = cspectc(y,u,t,fmin,fmax,Tw,frf,ldw,lplot)
%
%  CSPECTC  Computes cross spectral density estimates for measured time series.  
%
%  Usage: [Syu,f,Y,U,wdw,data] = cspectc(y,u,t,fmin,fmax,Tw,frf,ldw,lplot);
%
%  Description:
%
%    Estimates the one-sided cross spectral density 
%    and the two-sided discrete Fourier transform
%    using data windowing in the time domain to 
%    reduce leakage, and the periodogram method.  
%    The spectral density S and the discrete Fourier 
%    transform Y are computed using frequency 
%    resolution 1/(Tw*frf), where Tw <= T, and T = max(t)-min(t).  
%
%  Input:
%    
%       y = measured output time series.
%       u = measured input time series.
%       t = time vector.
%    fmin = minimum frequency, Hz.
%    fmax = maximum frequency, Hz.
%      Tw = time length of each window, s.
%     frf = frequency resolution factor, df=1/(Tw*frf).
%     ldw = data windowing flag:
%           = 1 for data windowing (default).
%           = 0 to omit the data windowing. 
%   lplot = plot flag:
%           = 1 for auto spectral density plot (default).
%           = 0 to skip the plot. 
%
%  Output:
%
%     Syu = cross spectral density.
%       f = vector of frequencies for Syu, Y, and U, Hz.
%       Y = discrete Fourier transform of y, stored columnwise for each window.
%       U = discrete Fourier transform of u, stored columnwise for each window.
%     wdw = time-domain windowing function.
%    data = matrix containing the windowed time domain data partitions.
%

%
%    Calls:
%      cvec.m
%      czts.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Feb 2007 - Created and debugged, EAM.
%      19 Feb 2007 - Added frf input and arbitrary frequency resolution, EAM.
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
y=cvec(y);
u=cvec(u);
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
if nargin < 8 || isempty(lplot)
  lplot=1;
end
%
%  Include data windowing when the 
%  data windowing flag is not specified.
%
if nargin < 7 || isempty(ldw)
  ldw=1;
end
%
%  Default frequency resolution increase is none, frf=1.
%
if nargin < 6 || isempty(frf)
  frf=1;
end
%
%  Average over 5 values when the window size
%  is not specified.
%
if nargin < 5 || isempty(Tw)
  Tw=ceil(T/3);
end
Tw=min(Tw,T);
L=round(Tw/dt);
%
%  Make L even, for convenience, so that L/2 is an integer.  
%
if mod(L,2)~=0
  L=L+1;
end
Tw=L*dt;
%
%  Use the finest frequency resolution possible
%  for the selected data window.  
%
f1=max(0,fmin);
f2=min(fs/2,fmax);
df=1/(Tw*frf);
f=[f1:df:f2]';
w=2*pi*f;
nf=length(f);
%
%  Must have nf <= L.
%
if nf > L
  error('Too many frequency points')
end
%
%  Window the data in the time domain 
%  to mitigate leakage. 
%
if ldw==1
%
%  Hanning window.
%
  wdw=0.5*(ones(L,1)-cos(2*pi*[0:1:L-1]'/(L-1)));
%
%  Bartlett window.
%
%  wdw=ones(L,1)-abs(([0:1:L-1]'-(L/2)*ones(L,1))/(L/2));
else
%
%  No data windowing.  
%
  wdw=ones(L,1);
end
wss=wdw'*wdw;
%
%  Extend the data record with zeros 
%  to accomodate 50 percent overlap 
%  for the data windows.
%
nw=round(2*T/Tw)-1;
Tr=(nw+1)*Tw/2;
N=round(Tr/dt) + 1;
if N > npts
  y=[y;zeros(N-npts,1)];
  u=[u;zeros(N-npts,1)];
end
%
%  L is the number of data points for each data window.  Each
%  column of matrix data corresponds to one data window.  
%
data=zeros(L,2,nw);
for j=1:nw
  il=1+round(L*(j-1)/2);
  ih=il + L -1;
  data([il:ih],1,j)=u(il:ih).*wdw;
  data([il:ih],2,j)=y(il:ih).*wdw;
end
%
%  Complex step for the chirp z-transform.
%
jay=sqrt(-1);
W=exp(-jay*2*pi*df*dt);
%
%  Stay on the unit circle in the z-plane,
%  and start at the initial frequency.  
%
A=1*exp(jay*2*pi*min(f)*dt);
%
%  Compute the chirp z-transform 
%  for each data window.  
%
Y=zeros(nf,nw);
U=zeros(nf,nw);
Sw=zeros(nf,nw);
for j=1:nw
  Y(:,j)=czts(squeeze(data(:,2,j)),nf,W,A);
  U(:,j)=czts(squeeze(data(:,1,j)),nf,W,A);
%
%  Compute the one-sided cross spectral 
%  density estimates.  Include the normalization 
%  to enforce Parceval's theorem.  
%
  Sw(:,j)=2*dt*(Y(:,j).*conj(U(:,j)))*df/wss;
end
%
%  For more than one data window (the usual case), 
%  average the individual spectral densities to 
%  reduce the variance of the spectral estimates.  
%  Finally, normalize the spectral estimates using wss 
%  and the number of windows nw, so that the sum of the
%  S values equals the mean square value of the time series.
%
if nw > 1
%
%  Average, using transpose without complex conjugatation.
%
  Syu=mean(Sw.').';
else
%
%  No averaging for a single window.
%
  Syu=Sw;
end
%
%  Optional cross spectral density plot.
%
if lplot==1
  plot(f,abs(Syu));
  xlabel('frequency  (Hz)');
  title('Cross Spectral Density');
end
return
