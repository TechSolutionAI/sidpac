function xd = roteom(u,x,c)
%
%  ROTEOM  Implements kinematic equations for rotational motion.  
%
%  Usage: xd = roteom(u,x,c);
%
%  Description:
%
%    Computes the Euler angle time derivatives 
%    using body-axis angular rates. 
%
%  Input:
%    
%    x  = Euler angle vector, [phi,the,psi]', rad.
%    u  = body-axis angular rate vector [p,q,r]', rad/s.
%    c  = vector or data structure of constants (dummy).
%
%  Output:
%
%    xd = Euler angle time derivative vector, [phid,thed,psid]', rad/s.
%

%
%    Calls:
%      euler2q.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Nov 1996 - Created and debugged, EAM.
%      22 May 2001 - Repaired call line inconsistency, EAM.
%      27 Mar 2012 - Modified heading angle kinematic equation 
%                    to use quaternions, to avoid gimbal lock, EAM.
%      10 Sep 2014 - Sized xd to avoid dimension mismatch, EAM.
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
xd=zeros(size(x));
%
%  psi equation.
%
% xd(3)=u(2)*sin(x(1))/cos(x(2)) + u(3)*cos(x(1))/cos(x(2));
%
%  Use quaternions to compute the derivative of heading angle, 
%  then use that result to compute the derivative of roll angle.  
%
q=euler2q(x(1),x(2),x(3));
q0=q(1); qx=q(2); qy=q(3); qz=q(4);
qd=0.5*[-qx, -qy, -qz;...
         q0, -qz,  qy;...
         qz,  q0, -qx;...
        -qy,  qx,  q0]*[u(1);u(2);u(3)];
q0d=qd(1); qxd=qd(2); qyd=qd(3); qzd=qd(4);
%
%  Compute the heading angle derivative using quaternions.
%
xd(3)=2*(qxd*qy*( - qx*qx - qy*qy - qz*qz + q0*q0)...
         + qyd*qx*( qx*qx + qy*qy - qz*qz + q0*q0)...
         + qzd*q0*( qx*qx - qy*qy + qz*qz + q0*q0)...
         + q0d*qz*( qx*qx - qy*qy - qz*qz - q0*q0)...
         + 2*(qx*qy*qz*qzd - qx*qy*q0*q0d - qz*q0*qx*qxd + qz*q0*qy*qyd))/...
      (qx*qx*(qx*qx + 2*(qy*qy - qz*qz + q0*q0))...
       + qy*qy*(qy*qy + 2*(qz*qz - q0*q0))...
       + qz*qz*(qz*qz + 2*q0*q0)...
       + q0*q0*q0*q0 + 8*qy*qz*qx*q0);
%
%  phi equation.
%
xd(1)=u(1) + sin(x(2))*xd(3);
%
%  the equation.
%
xd(2)=u(2)*cos(x(1)) - u(3)*sin(x(1));
return
