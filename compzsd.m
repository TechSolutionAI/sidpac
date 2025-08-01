function zsd = compzsd(z,t,wf,b,f)
%
%  COMPZSD  Computes smoothed numerical time derivatives using Fourier analysis and the Wiener filter. 
%
%  Usage: zsd = compzsd(z,t,wf,b,f);
%
%  Description:
%
%    Computes smoothed measured time series
%    derivatives using Fourier sine series coefficients 
%    and the Wiener filter in the frequency domain.  
%    The slope of the linear trend with time 
%    defined by the endpoints of z is included in zsd.  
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
%   zsd = smoothed vector or matrix measured time series derivatives.  
%

%
%    Calls:
%      lsmep.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      27 Dec 2001 - Created and debugged, EAM.
%      09 Jan 2002 - Added linear drift slope, EAM.
%      24 Feb 2002 - Corrected comments and added fcep input, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
%      30 Oct 2009 - Replaced xsmep with lsmep, removed fcep input, EAM.
%      02 Nov 2014 - Updated for generality, EAM.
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
gvs=zeros(npts,n);
wflim=0.0001;
for j=1:n,
  for k=1:npts,
    if wf(k,j)>=wflim 
      gvs(:,j)=gvs(:,j) + wf(k,j)*b(k,j)*2*pi*f(k)*cos(2*pi*f(k)*t);
    end
  end
end
%
%  Slope of the linear drift with time.
%
lslp=(z(npts,:)-z(1,:))/(t(npts)-t(1));
zsd=gvs + ones(npts,1)*lslp;
return
