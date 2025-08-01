function xr = qrot(q,x)
%
%  QROT  Quaternion rotation of input vector x.  
%
%  Usage: xr = qrot(q,x);
%
%  Description:
%
%    Computes the components of input vector x in an axis system
%    which is rotated by the quaternion q. 
%
%  Inputs:
%    
%    q = quaternion = [q0, qx, qy, qz]'.
%    x = input vector.
%
%  Output:
%
%    xr = rotated vector. 
%

%
%    Calls:
%      cvec.m
%      qmult.m
%      qconj.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      18 Mar 2017 - Created and debugged, EAM.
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
x=cvec(x);
if length(x)~=3
  error('Improper x input'),
end
qxr = qmult(qconj(q),qmult([0;x],q));
xr = qxr(2:4);
return
