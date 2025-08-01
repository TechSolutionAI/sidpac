function xd = dcmp_deq(p,u,x,c)
%
%  DCMP_DEQ  Implements aircraft kinematic equations for data compatibility analysis.  
%
%  Usage: xd = dcmp_deq(p,u,x,c);
%
%  Description:
%
%    Computes the state vector derivatives 
%    for data compatibility analysis.  
%
%  Input:
%    
%      p = vector of parameter values.
%      u = input vector = [ax,ay,az,p,q,r]'.
%      x = state vector = [u,v,w,phi,the,psi]'.
%      c = cell structure:
%          c.p0c   = vector of initial parameter values.
%          c.ipc   = index vector to select estimated parameters.
%          c.ims   = index vector to select measured states.
%          c.imo   = index vector to select model outputs.
%          c.x0    = initial state vector.
%          c.fdata = standard array of measured flight data, 
%                    geometry, and mass/inertia properties.  
%
%  Output:
%
%     xd = time derivative of the state vector.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      28 Oct 2000 - Created and debugged, EAM.
%      05 Sep 2008 - Incorporated quaternions to avoid gimbal lock, EAM.
%      07 Mar 2018 - Changed name from dcmp_eqs.m to dcmp_deq.m, EAM.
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
xd=zeros(length(x),1);
p0c=c.p0c;
ipc=c.ipc;
ims=c.ims;
g=32.174;
d2r=pi/180;
%
%  The fdata information was appended to u, to 
%  accommodate the numerical integration.
%  Use transpose to make fdata a row vector.  
%
fdata=u([6+1:length(u)])';
%
%  State vector indices in fdata.
%
xindx=[74,75,76,8,9,10]';
%
%  Substitute measured values for states 
%  as indicated by ims.
%
msindx=find(ims==1);
nms=length(msindx);
if nms > 0
  for j=1:nms
    x(msindx(j))=fdata(xindx(msindx(j)));
%
%  Convert Euler angle states to radians.
%
    if msindx(j) > 3
      x(msindx(j))=x(msindx(j))*d2r;
    end
  end
end
%
%  Assign the estimated parameter vector 
%  elements in p to the proper data compatibility 
%  parameter vector elements in pc.  
%
pc=p0c;
pindx=find(ipc==1);
np=length(pindx);
if np > 0
  pc(pindx)=p;
end
%
%  Kinematic equations for data compatibility analysis.
%
%  u equation.
xd(1)=(u(6)+pc(6))*x(2) - (u(5)+pc(5))*x(3) - g*sin(x(5)) + u(1) + pc(1);
%  v equation.
xd(2)=-(u(6)+pc(6))*x(1) + (u(4)+pc(4))*x(3) + g*cos(x(5))*sin(x(4)) + u(2) + pc(2);
%  w equation.
xd(3)=(u(5)+pc(5))*x(1) - (u(4)+pc(4))*x(2) + g*cos(x(5))*cos(x(4)) + u(3) + pc(3);
%
%  psi equation.
%
% xd(6)=(sin(x(4))*(u(5)+pc(5)) + cos(x(4))*(u(6)+pc(6)))/cos(x(5));
%
%  Use quaternions to compute the derivative of heading angle, 
%  then use that result to compute the derivative of roll angle.  
%
q=euler2q(x(4),x(5),x(6));
q0=q(1); qx=q(2); qy=q(3); qz=q(4);
qd=0.5*[-qx, -qy, -qz;...
         q0, -qz,  qy;...
         qz,  q0, -qx;...
        -qy,  qx,  q0]*[u(4)+pc(4);u(5)+pc(5);u(6)+pc(6)];
q0d=qd(1); qxd=qd(2); qyd=qd(3); qzd=qd(4);
%
%  Compute the heading angle derivative using quaternions.
%
xd(6)=2*(qxd*qy*( - qx*qx - qy*qy - qz*qz + q0*q0)...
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
xd(4)=(u(4)+pc(4)) + sin(x(5))*xd(6);
%
%  the equation.
%
xd(5)=(u(5)+pc(5))*cos(x(4)) - (u(6)+pc(6))*sin(x(4));
return
