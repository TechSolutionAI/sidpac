function [vt,beta,alpha,u,v,w] = airchk(fdata)
%
%  AIRCHK  Computes reconstructed air data for data compatibility analysis.
%
%  Usage: [vt,beta,alpha,u,v,w] = airchk(fdata);
%
%  Description:
%
%    Integrates body-axis translational kinematic equations
%    to obtain reconstructed air data.  This routine 
%    is used to assess compatibility of the measured data from
%    sensors for rigid-body translational motion.  
%
%  Input:
%    
%    fdata = flight test data array in standard configuration.
%
%  Output:
%
%       vt = reconstructed airspeed, ft/s.
%     beta = reconstructed sideslip angle, deg.
%    alpha = reconstructed angle of attack, deg.
%        u = reconstructed x body-axis velocity component, ft/s.
%        v = reconstructed y body-axis velocity component, ft/s.
%        w = reconstructed z body-axis velocity component, ft/s.
%

%
%    Calls:
%      rk2.m or rk2.mexw32
%      air_deq.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Jun 2001 - Created and debugged, EAM.
%      17 May 2006 - Corrected flow angle units, EAM.
%      29 Mar 2012 - Changed integrator to rk2, EAM.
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
[npts,n]=size(fdata);
t=fdata(:,1);
t=t-t(1)*ones(npts,1);
d2r=pi/180;
g=32.174;
%
%  Kinematic equation inputs.
%
uf=[fdata(:,[11:13])*g,fdata(:,[5:10])*d2r];
%
%  Initial conditions.
%
beta0=fdata(1,3)*d2r;
alpha0=fdata(1,4)*d2r;
x0=fdata(1,2)*[cos(alpha0)*cos(beta0),sin(beta0),sin(alpha0)*cos(beta0)]';
c=0.0;
%
%  Integrate the kinematic equations.
%
x=rk2('air_deq',uf,t,x0,c);
u=x(:,1);
v=x(:,2);
w=x(:,3);
%
%  Compute re-constructed outputs.
%
vt=sqrt(u.^2 + v.^2 + w.^2);
beta=asin(v./vt)/d2r;
alpha=atan(w./u)/d2r;
return
