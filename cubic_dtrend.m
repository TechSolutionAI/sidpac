function [zd,zctf,p] = cubic_dtrend(z,t)
%
%  CUBIC_DTREND  Computes a cubic detrend function for a noisy time series.  
%
%  Usage: [zd,zctf,p] = cubic_dtrend(z,t);
%
%  Description:
%
%    Computes a cubic trend function of time based on time series z,
%    then subtracts that trend from z and puts the result in zd. 
%
%  Input:
%    
%    z = vector or matrix of column vector time series.
%    t = time vector.
%
%  Output:
%
%     zd = z with best fit cubic trend function of time removed.
%   zctf = cubic trend function of time based on z.
%      p = cubic trend model parameter estimates.  
%

%
%    Calls:
%      lesq.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      18 Jan 2000 - Created and debugged, EAM.
%      17 Mar 2005 - Modified to handle matrices of column vectors, EAM.
%      17 Mar 2009 - Added output of cubic trend model parameter estimates, EAM.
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
[npts,nc]=size(z);
zd=zeros(npts,nc);
zctf=zeros(npts,nc);
p=zeros(4,nc);
%
%  Use least squares regression for z as
%  a function of polynomial terms in t to
%  find the cubic detrend function of time.
%
x=[ones(npts,1),t,t.*t,t.*t.*t];
for j=1:nc,
  [zctf(:,j),p(:,j),cvar,s2]=lesq(x,z(:,j));
  zd(:,j)=z(:,j)-zctf(:,j);
end
return
