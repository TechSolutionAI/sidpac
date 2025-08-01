function zszep = szep(z)
%
%  SZEP  Fixes smoothed endpoints of time series to zero.  
%
%  Usage: zszep = szep(z);
%
%  Description:
%
%    Removes a linear trend from each column of input matrix z
%    using smoothed endpoint estimates.  The resulting matrix zszep
%    consists of the columns of z with endpoints fixed to zero.
%
%  Input:
%    
%        z = vector or matrix of measured time series.
%
%  Output:
%
%    zszep = vector or matrix of measured time series
%            with smoothed endpoints fixed to zero.  
%

%
%    Calls:
%      lsmep.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 May 1995 - Created and debugged, EAM.
%      30 Oct 2009 - Replaced xsmep with lsmep, removed t input, EAM.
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
zsmep=lsmep(z);
iv=[0:1:npts-1]'/(npts-1);
zszep=zeros(npts,n);
for j=1:n,
  zszep(:,j)=zsmep(:,j)-ones(npts,1)*zsmep(1,j)-iv*(zsmep(npts,j)-zsmep(1,j));
end
return
