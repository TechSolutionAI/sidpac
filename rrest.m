function [rr,vbar] = rrest(z,zs)
%
%  RREST  Computes a noise covariance matrix estimate based on smoothed time series.
%
%  Usage: [rr,vbar] = rrest(z,zs);
%
%  Description:
%
%    Estimates the discrete noise covariance and residual mean values.  
%
%  Input:
%    
%      z = vector or matrix measured time series.
%     zs = smoothed vector or matrix time series.
%
%  Output:
%
%      rr = scalar or matrix discrete noise covariance estimate. 
%    vbar = residual mean values.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      01 Jul 1997 - Created and debugged, EAM.
%      21 Nov 2013 - Added residual mean value calculations and output, EAM.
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
rr=zeros(n,n);
vbar=mean(z-zs);
rr=(z-zs-ones(npts,1)*vbar)'*(z-zs-ones(npts,1)*vbar)/(npts-1);
return
