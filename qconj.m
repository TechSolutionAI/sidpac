function qc = qconj(q)
%
%  QCONJ  Converts the conjugate of quaternion q.  
%
%  Usage: qc = qconj(q);
%
%  Description:
%
%    Computes the conjugate of input quaternion q =[q0, qx, qy, qz]'.  
%
%  Inputs:
%    
%      q = quaternion = [q0, qx, qy, qz]'.
%
%  Output:
%
%      qc = conjugate of q = [q0, -qx, -qy, -qz]'. 
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      01 Mar 2017 - Created and debugged, EAM.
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
if length(q)~=4 
  error('Improper quaternion input'),
end
qc = q;
qc(2) = - qc(2);
qc(3) = - qc(3);
qc(4) = - qc(4);
return
