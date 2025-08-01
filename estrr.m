function rr = estrr(y,z)
%
%  ESTRR  Computes an estimate of the noise covariance matrix.  
%
%  Usage: rr = estrr(y,z);
%
%  Description:
%
%    Computes the discrete noise covariance matrix estimate, 
%    assuming the measurement noise processes are uncorrelated.  
%
%  Input:
%    
%     y = model output vector time history. 
%     z = measured output vector time history.
%
%  Output:
%
%    rr = discrete measurement noise covariance matrix estimate. 
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Jan 1997 - Created and debugged, EAM.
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
[npts,no]=size(z);
v=z-y;
rr=zeros(no,no);
for j=1:no,
  rr(j,j)=v(:,j)'*v(:,j)/npts;
end
return
