function [mag,ph,f,coh,Gyu,Syu,Syy,Suu,Y,U] = frespc(y,u,t,fmin,fmax,Tw,frf,ldw,lplot)
%
%  FRESPC  Computes the frequency response from measured input-output time series.  
%
%  Usage: [mag,ph,f,coh,Gyu,Syu,Syy,Suu,Y,U] = frespc(y,u,t,fmin,fmax,Tw,frf,ldw,lplot);
%
%  Description:
%
%    Estimates the single-input single-output (SISO) frequency
%    response and ordinary coherence using data windowing in the 
%    time domain to reduce leakage, and the periodogram method. 
%    The spectral density S and the discrete Fourier 
%    transform Y are computed using frequency 
%    resolution 1/(Tw*frf), where Tw <= T, and T = max(t)-min(t).  
%    Inputs Tw, frf, ldw, and lplot are optional.  
%    The defaults give windowed spectral density  
%    estimates with a frequency resolution of 5/T, 
%    with the plot included.  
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
%     mag = transfer function magnitude, dB.
%      ph = phase angle, deg.
%       f = frequency vector, Hz.
%     coh = ordinary coherence.
%     Gyu = frequency response, Syu./Suu.
%     Syu = cross spectral density.
%     Syy = output auto spectral density.
%     Suu = input auto spectral density.
%       Y = discrete Fourier transform of y, stored columnwise for each window.
%       U = discrete Fourier transform of u, stored columnwise for each window.
%

%
%    Calls:
%      cvec.m
%      spectc.m
%      cspectc.m
%      plotbode.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Feb 2007 - Created and debugged, EAM.
%      16 Feb 2007 - Added frf input and arbitrary frequency resolution, EAM.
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
if nargin < 9 || isempty(lplot)
  lplot=1;
end
%
%  Include data windowing when the 
%  data windowing flag is not specified.
%
if nargin < 8 || isempty(ldw)
  ldw=1;
end
%
%  Default frequency resolution increase is none, frf=1.
%
if nargin < 7 || isempty(frf)
  frf=1;
end
%
%  Average over 5 values when the window size
%  is not specified.
%
if nargin < 6 || isempty(Tw)
  Tw=ceil(T/3);
end
Tw=min(Tw,T);
%
%  Find the auto spectral densities and discrete Fourier transforms.
%
[Syy,f,Y]=spectc(y,t,fmin,fmax,Tw,frf,ldw,lplot);
[Suu,f,U]=spectc(u,t,fmin,fmax,Tw,frf,ldw,lplot);
%
%  Find the cross spectral density.
%
[Syu,f]=cspectc(y,u,t,fmin,fmax,Tw,frf,ldw,lplot);
%
%  Compute the frequency response, magnitude, phase, and coherence.
%
d2r=pi/180;
w=2*pi*f;
nf=length(f);
Gyu=zeros(nf,1);
mag=zeros(nf,1);
ph=zeros(nf,1);
coh=zeros(nf,1);
zindx=find(Suu~=0);
if ~isempty(zindx)
  Gyu(zindx)=Syu(zindx)./Suu(zindx);
  mag(zindx)=20*log10(abs(Gyu(zindx)));
  ph(zindx)=atan2(imag(Gyu(zindx)),real(Gyu(zindx)));
  coh(zindx)=(Syu(zindx).*conj(Syu(zindx)))./(Suu(zindx).*Syy(zindx));
end
ph=unwrap(ph,pi)/d2r;
%
%  Adjust the phase angles
%  if more than half are outside
%  the range [-180, 180] deg.
%
pli=find(ph<-180);
if length(pli) > nf/2
  ph=ph+360;
end
pli=find(ph>180);
if length(pli) > nf/2
  ph=ph-360;
end
%
%  Optional Bode plot, limited to 10 rad/s maximum frequency.
%
if lplot==1
  plotbode(w,mag,ph),
end
return
