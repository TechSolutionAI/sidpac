function [phi,the,psi] = q2euler(q)
%
%  Q2EULER  Converts quaternion q to Euler angles.  
%
%  Usage: [phi,the,psi] = q2euler(q);
%
%  Description:
%
%    Computes the Euler angles using the yaw-pitch-roll sequence 
%    from the input quaternion q =[q0, qx, qy, qz].  
%    If q is a matrix of row vector quaternions, 
%    then the outputs phi, the, and psi are column vectors.  
%
%  Input:
%    
%    q = quaternion = [q0, qx, qy, qz].
%
%  Output:
%
%    phi = Euler roll angle, rad.
%    the = Euler pitch angle, rad.
%    psi = Euler yaw angle, rad.
%

%
%    Calls:
%      euler_limit.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      31 Aug 2008 - Created and debugged, EAM.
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
if size(q,2)==1
  q=q';
end
[n,m]=size(q);
if m~=4
  error('\n\n Improper quaternion input \n\n'),
end
q0=q(:,1);
qx=q(:,2);
qy=q(:,3);
qz=q(:,4);
%
%  Convert quaternion to Euler angles.
%
%  Enforce -1 <= sin(the) <= 1.
%
sthe=max(-1*ones(n,1),min(2*(qx.*qz-q0.*qy),ones(n,1)));
phi=zeros(n,1);the=zeros(n,1);psi=zeros(n,1);
for i=1:n,
  if (abs(abs(sthe(i))-1)) < eps
    psi(i)=0;
    phi(i)=2*asin(qx(i)/cos(pi/4))+sign(sthe(i))*psi(i);
    the(i)=sign(sthe(i))*pi/2;
  else
    phi(i)=atan2(2*(qy(i)*qz(i) + q0(i)*qx(i)),(q0(i)*q0(i)-qx(i)*qx(i)-qy(i)*qy(i)+qz(i)*qz(i)));
    the(i)=-asin(sthe(i));
    psi(i)=atan2(2*(qx(i)*qy(i) + q0(i)*qz(i)),(q0(i)*q0(i)+qx(i)*qx(i)-qy(i)*qy(i)-qz(i)*qz(i)));
  end
  [phi(i),the(i),psi(i)] = euler_limit(phi(i),the(i),psi(i));
end
return
