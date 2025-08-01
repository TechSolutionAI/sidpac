function zsmep = lsmep(z)
%
%  LSMEP  Local endpoint smoothing.  
%
%  Usage: zsmep = lsmep(z);
%
%  Description:
%
%    Smoothes the endpoints of a measured time
%    series z using the local polynomial smoothing technique 
%    implemented in SIDPAC program lsmoo.m.  
%
%  Input:
%    
%        z = vector or matrix of measured time series.
%
%  Output:
%
%    zsmep = vector or matrix of measured time series
%            with smoothed endpoints.  
%

%
%    Calls:
%      lsmoo.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      29 Oct 2009 - Created and debugged, EAM.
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
zsmep=z;
%
%  Using zs=lsmoo(z,5,3) is equivalent to using zs=csmep(z,t,10*dt).
%  Using zs=lsmoo(z,10,3) had best accuracy using Monte Carlo simulation, 
%  compared to zs=xsmep(z,2,dt) and zs=csmep(z,t,0.2).
%
zs=lsmoo(z,10,3);
zsmep(1,:)=zs(1,:);
zsmep(npts,:)=zs(npts,:);
return
