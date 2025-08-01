function [y,x] = dcmp(p,u,t,x0,c)
%
%  DCMP  Computes reconstructed outputs for data compatibility analysis.
%
%  Usage: [y,x] = dcmp(p,u,t,x0,c);
%
%  Description:
%
%    Dynamic model file for data compatibility analysis 
%    using output-error parameter estimation.
%
%  Input:
%
%     p = vector of parameter values.
%     u = matrix of column vector inputs 
%         = [ax,ay,az,p,q,r,u,v,w,phi,the,psi].
%     t = time vector.
%    x0 = initial state vector.
%     c = cell structure (defined in dcmp_psel.m):
%         c.p0c = vector of initial parameter values.
%         c.ipc = index vector to select the parameters to be estimated.
%         c.ims = index vector to select measured states.
%         c.imo = index vector to select model outputs.
%          c.x0 = initial state vector.
%       c.fdata = standard array of measured flight data, 
%                 geometry, and mass/inertia properties.  
%
%  Output:
%
%     y = matrix of column vector model outputs 
%         = [vt,alpha,beta,phi,the,psi].
%     x = matrix of column vector model states 
%         = [u,v,w,phi,the,psi].
%

%
%    Calls:
%      dcmp_deq.m
%      cvec.m
%      euler_limit.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Oct 2000 - Created and debugged, EAM.
%      28 Oct 2000 - Added general model structure capability, EAM.
%      29 Nov 2000 - Switched numerical integration 
%                    to 3rd order Adams-Bashforth, EAM.
%      24 Mar 2006 - Combined with dcmp_out.m, EAM.
%      25 Oct 2006 - Added code for flank angle, EAM.
%      05 Sep 2008 - Added Euler angle limiting, EAM.
%      27 Mar 2012 - Modified to be consistent with ac_sim.m, EAM.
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

%
%  Check input dimensions.
%
[npts,ni]=size(u);
if npts~=length(t)
  error('Length of u and t not compatible')
end
%
%  Initialization.
%
p0c=c.p0c;
ipc=c.ipc;
ims=c.ims;
imo=c.imo;
fdata=c.fdata;
npts=length(t);
n=length(x0);
d2r=pi/180;
%
%  Compute state vector time history.  
%
%  Integration time decreases by approximately
%  a factor of two from rk4 to rk2, and ab3 is 
%  faster than rk2 by another factor of 2.  
%  However, the integration accuracy degrades
%  significantly using ab3 in many cases.  
%
%  iopt = integration method flag:
%         = 0 for ab3
%         = 1 for rk2
%         = 2 for rk4
iopt=1;
%
%  Numerical integration.
%
%  Only pass the first nchnls signals from the fdata matrix, 
%  to be consistent with the array definitions inside nldyn_deq.c.
%
nchnls = 90;
if iopt==0
  x = adamb3('dcmp_deq',p,[u,fdata(:,[1:nchnls])],t,x0,c);
elseif iopt==1
  x = runk2('dcmp_deq',p,[u,fdata(:,[1:nchnls])],t,x0,c);
else
  x = runk4('dcmp_deq',p,[u,fdata(:,[1:nchnls])],t,x0,c);
end
%
%  Limit the Euler angles to valid ranges.
%
[x(:,4),x(:,5),x(:,6)]=euler_limit(x(:,4),x(:,5),x(:,6));
%
%  Compute output vector time histories 
%  according to imo, and substitute measured 
%  state time histories as indicated by ims.  
%
%  State vector indices in fdata.
%
xindx=[74,75,76,8,9,10]';
%
%  Substitute measured values for states 
%  as indicated by ims.
%
msindx=find(ims==1);
if ~isempty(msindx)
  for j=1:length(msindx)
    x(:,msindx(j))=fdata(:,xindx(msindx(j)));
%
%  Convert angular states to radians.
%
    if msindx(j) > 3
      x(:,msindx(j))=x(:,msindx(j))*d2r;
    end
  end
end
%
%  Assign the parameter vector elements in p 
%  to the proper data compatibility 
%  parameter vector elements in pc.
%  Need this here because the output equations 
%  require elements of the pc vector. 
%
pc=p0c;
pindx=find(ipc==1);
np=length(pindx);
if np > 0
  pc(pindx)=p;
end
%
%  Output equations.
%
y=zeros(npts,n);
%
%  Longitudinal outputs.
%
%  Airspeed.
%
vt0=sqrt(x(1,1)*x(1,1) + x(1,2)*x(1,2) + x(1,3)*x(1,3));
y(:,1)=(1+pc(7))*(sqrt(x(:,1).^2 + x(:,2).^2 + x(:,3).^2) - vt0*ones(npts,1)) ...
                + (vt0 + pc(10))*ones(npts,1);
% y(:,1)=(1+pc(7))*sqrt(x(:,1).^2 + x(:,2).^2 + x(:,3).^2) + pc(10);
%
%  Angle of attack.
%
alf0=atan2(x(1,3),x(1,1));
y(:,3)=(1.0+pc(9))*(atan2(x(:,3),x(:,1)) - alf0*ones(npts,1)) ...
                  + (alf0 + pc(12))*ones(npts,1);
% y(:,3)=(1.0+pc(9))*atan2(x(:,3),x(:,1)) + pc(12);
%
%  Euler pitch angle.
%
the0=x(1,5);
y(:,5)=(1.0+pc(14))*(x(:,5)-the0*ones(npts,1)) + (the0 + pc(17))*ones(npts,1);
% y(:,5)=(1.0+pc(14))*x(:,5) + pc(17);
%
%
%  Lateral / Directional outputs.
%
%  Sideslip angle.
%
beta0=asin(x(1,2)/sqrt(x(1,1)^2 + x(1,2)^2+ x(1,3)^2));
y(:,2)=(1.0+pc(8))*(asin(x(:,2)./sqrt(x(:,1).^2 + x(:,2).^2 + x(:,3).^2)) ...
                    - beta0*ones(npts,1)) + (beta0 + pc(11))*ones(npts,1);
% y(:,2)=(1.0+pc(8))*(asin(x(:,2)./...
%                     sqrt(x(:,1).^2 + x(:,2).^2 + x(:,3).^2)) + pc(11);
%
%  Flank angle.
%
% beta0=atan(x(1,2)/x(1,3));
% y(:,2)=(1.0+pc(8))*(atan(x(:,2)./x(:,3))...
%                     - beta0*ones(npts,1)) + (beta0 + pc(11))*ones(npts,1);
% y(:,2)=(1.0+pc(8))*atan(x(:,2)./x(:,3)) + pc(11);
%
%  Euler roll angle.
%
phi0=x(1,4);
y(:,4)=(1.0+pc(13))*(x(:,4)-phi0*ones(npts,1)) + (phi0 + pc(16))*ones(npts,1);
% y(:,4)=(1.0+pc(13))*x(:,4) + pc(16);
%
%  Euler yaw angle.
%
psi0=x(1,6);
y(:,6)=(1.0+pc(15))*(x(:,6)-psi0*ones(npts,1)) + (psi0 + pc(18))*ones(npts,1);
% y(:,6)=(1.0+pc(15))*x(:,6) + pc(18);
%
%  Include only the selected model outputs. 
%
y=y(:,imo==1);
return
