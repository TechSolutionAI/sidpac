function [snr,zs,zn,fco,rr] = compsnr(z,t,fc,lplot,auto,lco,lpo)
%
%  COMPSNR  Estimate signal-to-noise ratio using optimal global Fourier smoothing. 
%
%  Usage: [snr,zs,zn,fco,rr] = compsnr(z,t,fc,lplot,auto,lco,lpo);
%
%  Description:
%
%    Computes signal-to-noise ratio based on smoothed time series and noise 
%    estimates from measured data, using global optimal Fourier smoothing.  
%    The analyst can select signal cut-off frequency  
%    for the deterministic signal, based on the Lanczos sine series
%    spectrum.  Inputs fc, lplot, auto, and lco are optional.  
%
%  Input:
%    
%      z = vector or matrix of column vector measured time series.
%      t = time vector.
%     fc = cutoff frequency in Hz for low pass filtering when auto=-1, 
%          otherwise this cutoff frequency only applies to the endpoints (default = 1.0).
%  lplot = plot flag:
%          = 1 for smoothing plots.
%          = 0 to skip the plots (default). 
%   auto = flag indicating type of operation:
%          =  1 for automatic  (no user input required, default).
%          =  0 for manual  (user input required).
%          = -1 to use fc as the overall cutoff frequency (no user input required).
%    lco = flag indicating type of frequency-domain cutoff:
%          =  1 for ideal (discontinuous) filter cutoff
%          =  0 for optimal Wiener filter cutoff, based on the data (default)
%    lpo = printed output flag:
%          =  1 for printed output (default)
%          =  0 for no printed output 
%
%  Output:
%
%    snr = signal-to-noise ratio.
%     zs = vector or matrix of column vector smoothed time series.
%     zn = vector or matrix of column vector noise time series.
%    fco = cutoff frequency, Hz.
%     rr = discrete noise covariance matrix estimate.
%

%
%    Calls:
%      smoo.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     09 Feb 2012 - Created and debugged, EAM.  
%     11 Apr 2013 - Added printed output flag lpo, EAM.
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
[npts,n]=size(z);
%
%  Provide default inputs, if necessary.
%
if nargin < 7 || isempty(lpo)
  lpo=1;
end
if nargin < 6 || isempty(lco)
  lco=0;
end
if nargin < 5 || isempty(auto)
  auto=1;
end
if nargin < 4 || isempty(lplot)
  lplot=0;
end
if nargin < 3 || isempty(fc)
  fc=1.0;
end
if length(fc)~=n
  fc=fc(1)*ones(n,1);
end
%
%  Smooth the measured time series.
%
[zs,fco,rr,snr,b,f,wf,gv,sigab,nseab] = smoo(z,t,fc,lplot,auto,lco,lpo);
zn=z-zs;
return
