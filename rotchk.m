function [phi,the,psi] = rotchk(fdata)
%
%  ROTCHK  Computes reconstructed Euler angles for data compatibiliy analysis.
%
%  Usage: [phi,the,psi] = rotchk(fdata);
%
%  Description:
%
%    Integrates body-axis rotational kinematic equations
%    to obtain reconstructed Euler angle time histories.  
%    This routine is used to assess compatibility of the
%    measured data from sensors for rigid-body rotational motion.  
%
%  Input:
%    
%    fdata = flight data array in standard configuration.
%
%  Output:
%
%    phi = reconstructed Euler roll angle, deg.
%    the = reconstructed Euler pitch angle, deg.
%    psi = reconstructed Euler yaw angle, deg.
%

%
%    Calls:
%      rk2.m or rk2.mexw32
%      roteom.m
%      euler_limit.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Nov 1996 - Created and debugged, EAM.
%      27 Mar 2012 - Added Euler angle limiting, EAM.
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
u=fdata(:,[5:7])*d2r;
x0=fdata(1,[8:10])'*d2r;
c=0.0;
x=rk2('roteom',u,t,x0,c);
[x(:,1),x(:,2),x(:,3)]=euler_limit(x(:,1),x(:,2),x(:,3));
phi=x(:,1)/d2r;
the=x(:,2)/d2r;
psi=x(:,3)/d2r;
return
