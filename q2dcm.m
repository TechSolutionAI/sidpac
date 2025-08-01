function dcm = q2dcm(q)
%
%  Q2DCM  Converts quaternion q to direction cosine matrix dcm.  
%
%  Usage: dcm = q2dcm(q);
%
%  Description:
%
%    Computes the direction cosine matrix dcm
%    from the input quaternion q =[q0, qx, qy, qz]'.  
%
%  Inputs:
%    
%      q = quaternion = [q0, qx, qy, qz]'.
%
%  Output:
%
%    dcm = direction cosine matrix.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 Feb 2017 - Created and debugged, EAM.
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
%
% d11 = q(1)*q(1) + q(2)*q(2) - q(3)*q(3) - q(4)*q(4);
d11 = 1 - 2*(q(3)*q(3) + q(4)*q(4));
d12 = 2*(q(2)*q(3) + q(1)*q(4));
d13 = 2*(q(2)*q(4) - q(1)*q(3));
d21 = 2*(q(2)*q(3) - q(1)*q(4));
% d22 = q(1)*q(1) - q(2)*q(2) + q(3)*q(3) - q(4)*q(4);
d22 = 1 - 2*(q(2)*q(2) + q(4)*q(4));
d23 = 2*(q(3)*q(4) + q(1)*q(2));
d31 = 2*(q(2)*q(4) + q(1)*q(3));
d32 = 2*(q(3)*q(4) - q(1)*q(2));
% d33 = q(1)*q(1) - q(2)*q(2) - q(3)*q(3) + q(4)*q(4);
d33 = 1 - 2*(q(2)*q(2) + q(3)*q(3));
%
dcm = [[d11, d12, d13];...
       [d21, d22, d23];...
       [d31, d32, d33]];
return
