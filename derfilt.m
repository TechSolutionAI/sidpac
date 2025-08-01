function aa = derfilt(av,dt)
%
%  DERFILT  Derivative filter.  
%
%  Usage: aa = derfilt(av,dt);
%
%  Description:
%
%    Computes smoothed derivatives of measured time series 
%    using only past and current values.
%
%  Input:
%    
%    av = matrix of column vector time series.
%    dt = sampling interval, s.
%
%  Output:
%
%    aa = smoothed time derivative of column vector time series.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Feb 2000 - Created and debugged, EAM.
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
[npts,n]=size(av);
aa=zeros(npts,n);
for j=5:npts,
  aa(j,:)=(54*av(j,:)-13*av(j-1,:)-40*av(j-2,:)...
            -27*av(j-3,:)+26*av(j-4,:))/(70*dt);
end
return
