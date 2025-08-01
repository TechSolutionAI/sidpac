function ud = dband(u,d)
%
%  DBAND  Applies a dead band to a time series.  
%
%  Usage: ud = dband(u,d);
%
%  Description:
%
%    Applies a dead band with amplitude d 
%    centered at zero to the input vector u.
%
%  Input:
%    
%    u = input vector.  
%    d = dead band amplitude.
%
%  Output:
%
%   ud = input vector with dead band of amplitude d.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Jun 1993 - Created and debugged, EAM.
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
[npts,ni]=size(u);
ud=u;
d=abs(d);
for j=1:ni,
  indx=find(abs(u(:,j))<=d);
  ud(indx,j)=zeros(length(indx),1);
  indx=find(u(:,j)>d);
  ud(indx,j)=u(indx,j)-d*ones(length(indx),1);
  indx=find(u(:,j)<-d);
  ud(indx,j)=u(indx,j)+d*ones(length(indx),1);
end
return
