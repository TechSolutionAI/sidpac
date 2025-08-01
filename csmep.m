function zsmep = csmep(z,t,ts)
%
%  CSMEP  Computes smoothed endpoints for a noisy time series using a local cubic least squares fit.  
%
%  Usage: zsmep = csmep(z,t,ts);
%
%  Description:
%
%    Determines smoothed endpoints for the input measured time 
%    series z using a cubic least squares fit to the first ts seconds 
%    of the time vector t.  Input ts can be a scalar to apply the 
%    same interval to all columns of z, or a vector to apply 
%    different values of ts to each column of z.  
%
%  Input:
%    
%      z = vector or matrix of measured time series.
%      t = time vector.
%     ts = initial time interval for the spline fit, s.
%
%  Output:
%
%   zsmep = vector or matrix of measured time series
%           with smoothed endpoints.  
%

%
%    Calls:
%      cubic_dtrend.m
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      17 Feb 2001 - Created and debugged, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
%      29 Oct 2009 - Added smoothing of the final endpoint, EAM.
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
ts=cvec(ts);
%
%  Fill in values for ts, if necessary.
%
if length(ts) < n
  nt=length(ts);
  ts=[ts;ts(nt)*ones(n-nt,1)];
end
dt=t(2)-t(1);
zsmep=z;
for j=1:n,
  ncf=round(ts(j)/dt) + 1;
  [zd,zctf] = cubic_dtrend(z([1:ncf],j),t(1:ncf));
  zsmep(1,j)=zctf(1);
%
%  Use a time vector set to zero at the endpoint,
%  and becoming negative on the interior.  This avoids
%  numerical problems in the least squares solution inside cubic_dtrend.m.
%
  [zd,zctf] = cubic_dtrend(z([npts-ncf+1:npts],j),t(npts-ncf+1:npts)-t(npts));
  zsmep(npts,j)=zctf(end);
end
return
