function [y,x,accel] = nldyn(p,u,t,x0,c)
%
%  NLDYN  Solves the nonlinear aircraft equations of motion for output-error parameter estimation.  
%
%  Usage: [y,x,accel] = nldyn(p,u,t,x0,c);
%
%  Description:
%
%    Dynamic model file for output-error parameter estimation 
%    using full nonlinear aircraft dynamics. 
%
%  Input:
%
%      p = vector of parameter values.
%      u = matrix of control vectors.
%      t = time vector.
%     x0 = initial state vector.
%      c = cell structure:
%          c.p0oe   = vector of initial parameter values.
%          c.ipoe   = index vector to select estimated parameters.
%          c.ims    = index vector to select measured states.
%          c.imo    = index vector to select model outputs.
%          c.imc    = index vector to select nondimensional 
%                     coefficients to model.
%          c.x0     = initial state vector.
%          c.u0     = initial control vector.
%          c.fdata  = standard array of measured flight data, 
%                     geometry, and mass/inertia properties.  
%
%  Output:
%
%       y = model output vector time history 
%           = [vt,beta,alpha,p,q,r,phi,the,psi].
%       x = model state vector time history 
%           = [vt,beta,alpha,p,q,r,phi,the,psi].
%   accel = acceleration output vector time history 
%           = [ax,ay,az,pdot,qdot,rdot].
%

%
%    Calls:
%      nldyn_deq.m
%      runk2a.m
%      adamb3a.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Sep 2001 - Created and debugged, EAM.
%      14 Oct 2001 - Modified to use numerical integration routines, EAM.
%      23 Jul 2002 - Incorporated numerical integration and output calculation, EAM.  
%      17 May 2004 - Re-defined input c, EAM.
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
%
%  The runk2a.m code is a duplication of runk2.m, 
%  except that the acceleration outputs are saved 
%  at each time step.  The same applies to adamb3a.m 
%  and adamb3.m, and runk4a.m and runk4.m.  
%
iopt=1;
%
%  Numerical integration.
%
%  Only pass the first nchnls signals from the fdata matrix, 
%  to be consistent with the array definitions inside nldyn_deq.c.
%
nchnls = 90;
if iopt==0
  [x,accel] = adamb3a('nldyn_deq',p,[u,fdata(:,[1:nchnls])],t,x0,c);
elseif iopt==1
  [x,accel] = runk2a('nldyn_deq',p,[u,fdata(:,[1:nchnls])],t,x0,c);
else
  [x,accel] = runk4a('nldyn_deq',p,[u,fdata(:,[1:nchnls])],t,x0,c);
end
%
%  Compute output vector time histories 
%  according to imo, and substitute measured 
%  state time histories as indicated by ims.  
%
%  State vector indices in fdata.
%
xindx=[2:10]';
%
%  Substitute measured values for states 
%  as indicated by ims.
%
msindx=find(ims==1);
if ~isempty(msindx)
  for j=1:length(msindx)
    x(:,msindx(j))=fdata(:,xindx(msindx(j)));
%
%  Convert all states to radians, except airspeed.
%
    if msindx(j)~=1
      x(:,msindx(j))=x(:,msindx(j))*d2r;
    end
  end
end
%
%  Output equations.
%
y=zeros(npts,n+6);
%
%  Airspeed.
%
y(:,1)=x(:,1);
%
%  Sideslip angle.
%
y(:,2)=x(:,2);
%
%  Angle of attack.
%
y(:,3)=x(:,3);
%
%  Angular rates.  
%
y(:,[4:6])=x(:,[4:6]);
%
%  Euler angles.
%
y(:,[7:9])=x(:,[7:9]);
%
%  Translational accelerations.
%
y(:,[10:12])=accel(:,[1:3]);
%
%  Angular accelerations.
%
y(:,[13:15])=accel(:,[4:6]);
%
%  Include only the selected model outputs. 
%
y=y(:,imo==1);
return
