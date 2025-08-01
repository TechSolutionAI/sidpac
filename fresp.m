function [mag,ph,f,coh,Gyu,Syu,Syy,Suu,Y,U,ff] = fresp(y,u,t,fmin,fmax,navg,ldw,lplot)
%
%  FRESP  Computes the frequency response from measured input-output time series.  
%
%  Usage: [mag,ph,f,coh,Gyu,Syu,Syy,Suu,Y,U,ff] = fresp(y,u,t,fmin,fmax,navg,ldw,lplot);
%
%  Description:
%
%    Estimates the single-input single-output (SISO) frequency
%    response and ordinary coherence using data windowing in the 
%    time domain to reduce leakage, and bin summing in the frequency 
%    domain to reduce random error.  The Fourier transforms Y and U are 
%    computed on the finest possible frequency grid (df = 1/T, where T
%    is the data record length), then navg values are summed to 
%    compute each spectral density estimate at the midpoint
%    of the summed frequencies.  Accordingly, more averages 
%    (higher integer values of navg) corresponds to a larger
%    window and coarser frequency resolution.  The variance 
%    of the power spectral density estimates = (1/navg)*100 percent
%    of the spectral density estimates.  Inputs navg and lplot  
%    are optional.  The defaults give windowed spectral density  
%    estimates with a frequency resolution of 5/T and variance 
%    equal to 20 percent of the estimated spectral densities, 
%    with the plot included.  
%
%  Input:
%    
%       y = time series vector.
%       u = time series vector.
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
%     mag = transfer function magnitude, dB.
%      ph = phase angle, deg.
%       f = frequency vector, Hz.
%     coh = ordinary coherence.
%     Gyu = frequency response, Syu./Suu.
%     Syu = cross spectral density.
%     Syy = output auto spectral density.
%     Suu = input auto spectral density.
%       Y = discrete Fourier transform of y on a fine frequency grid.  
%       U = discrete Fourier transform of u on a fine frequency grid.  
%      ff = fine grid vector of frequencies corresponding to the elements of Y, Hz.
%

%
%    Calls:
%      cvec.m
%      spect.m
%      cspect.m
%      plotbode.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      12 Apr 1996 - Created and debugged, EAM.
%      06 Feb 2007 - Corrected code, introduced call to cspect.m, EAM.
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
%  Use 5 averages when the number of 
%  averages navg is not specified.
%
if nargin < 6 || isempty(navg)
  navg=5;
end
if any(size(navg)~=1)
  error('Input navg must be a scalar')
end
%
%  Find the auto spectral densities and discrete Fourier transforms.
%
[Syy,f,Y,ff]=spect(y,t,fmin,fmax,navg,ldw,lplot);
[Suu,f,U,ff]=spect(u,t,fmin,fmax,navg,ldw,lplot);
%
%  Find the cross spectral density.
%
[Syu,f,Y,U,ff]=cspect(y,u,t,fmin,fmax,navg,ldw,lplot);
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
