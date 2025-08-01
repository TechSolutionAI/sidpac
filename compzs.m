function [zs,gvs] = compzs(z,t,wf,b,f)
%
%  COMPZS  Constructs smoothed time series from Fourier sine series coefficients and the Wiener filter.  
%
%  Usage: [zs,gvs] = compzs(z,t,wf,b,f);
%
%  Description:
%
%    Reconstructs smoothed time series using 
%    Fourier sine series coefficients and the Wiener filter
%    in the frequency domain.  Endpoints are not affected, 
%    so the trend represented by the endpoints of z 
%    is duplicated for zs.  
%
%  Input:
%    
%     z = vector or matrix measured time series.
%     t = time vector, s.
%    wf = vector or matrix Wiener filter in the frequency domain.  
%     b = vector or matrix of Fourier sine series coefficients 
%         for detrended time series reflected about the origin. 
%     f = vector of frequencies for the Fourier sine series coefficients.  
%
%  Output:
%
%    zs = smoothed vector or matrix time series. 
%   gvs = detrended smoothed vector or matrix time series.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      04 May 1997 - Created and debugged, EAM.
%      04 Oct 2004 - Modified for possibly truncated b, EAM.
%      16 Feb 2012 - Added zsd output, EAM.
%      24 May 2013 - Renamed output zsd to gvs, EAM.
%      24 Oct 2014 - Added t and f inputs, for generality, EAM.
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
nf=size(b,1);
gvs=zeros(npts,n);
wflim=0.0001;
for j=1:n,
  for k=1:nf,
    if wf(k,j)>=wflim 
      gvs(:,j)=gvs(:,j) + wf(k,j)*b(k,j)*sin(2*pi*f(k)*t);
    end
  end
end
%
%  Use dt=1 for reconstruction call to fftsinser.m, 
%  because frequency vector output is not needed. 
%
% gvs=fftsinser(wf.*b,1,-1);
%
%  Replace the removed time-domain trend.
%
iv=[0:1:npts-1]'/(npts-1);
zs=gvs + ones(npts,1)*z(1,:) + iv*(z(npts,:)-z(1,:));
return
