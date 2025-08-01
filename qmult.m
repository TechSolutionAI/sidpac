function q = qmult(q1,q2)
%
%  QMULT  Quaternion multiplication.  
%
%  Usage: q = qmult(q1,q2);
%
%  Description:
%
%    Computes q = q1*q2 using quaternion multiplication. 
%    Inputs q1 and q2 are quaternions, and the computed 
%    result is the quaternion product q =[q0, qx, qy, qz]' = q1 * q2.  
%
%  Inputs:
%    
%    q1 = quaternion = [q10, q1x, q1y, q1z]'.
%    q2 = quaternion = [q20, q2x, q2y, q2z]'.
%
%  Output:
%
%    q = quaternion product = [q0, qx, qy, qz]' = q1 * q2.
%

%
%    Calls:
%      cvec.m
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
q1=cvec(q1);
q2=cvec(q2);
if length(q1)~=4 || length(q2)~=4
  error('Improper quaternion input'),
end
M = [[q1(1),-q1(2),-q1(3),-q1(4)];...
     [q1(2), q1(1),-q1(4), q1(3)];...
     [q1(3), q1(4), q1(1),-q1(2)];...
     [q1(4),-q1(3), q1(2), q1(1)]];
q = M*q2;
return
