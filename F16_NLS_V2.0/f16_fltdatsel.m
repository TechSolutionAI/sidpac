function [fdata,t] = f16_fltdatsel(y,u,t,c)
%
%  F16_FLTDATSEL  Arranges F-16 nonlinear aircraft simulation data in standard SIDPAC format.
%
%  Usage: [fdata,t] = f16_fltdatsel(y,u,t,c);
%
%  Description:
%
%    Arranges F-16 nonlinear aircraft simulation data 
%    in standard SIDPAC format.
%
%  Input:
%    
%    y = matrix of output vectors.
%    u = matrix of control vectors.
%    t = time vector.
%    c = vector of mass/inertia constants.
%
%  Output:
%
%    fdata = flight data array in standard SIDPAC format.
%        t = time vector.
%

%
%    Calls:
%      atm.m
%      compfc.m
%      compmc.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      04 Dec 2006 - Created and debugged, EAM.
%      25 Apr 2010 - Updated to include longitudinal CG position, EAM.
%      23 Jul 2015 - Added body axis velocity components, EAM.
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
%  Assign constants.
%
npts=length(t);
fdata=zeros(npts,90);
r2d=180/pi;
cbar=c.cbar;	          % ft
bspan=c.bspan;	        % ft
sarea=c.sarea;          % ft2
iyy=1/c.c(7);           % slug-ft2
ixz=c.c(6)*iyy;         % slug-ft2
izz=ixz*c.c(3)/c.c(4);  % slug-ft2
ixx=ixz*c.c(9)/c.c(4);  % slug-ft2
mass=c.mass;            % slug
%
%  Assign data channels.
%
fdata(:,1)=t;
t=t-t(1);
fdata(:,2)=y(:,1);
fdata(:,3)=y(:,2)*r2d;
fdata(:,4)=y(:,3)*r2d;
fdata(:,[5:7])=y(:,[4:6])*r2d;
fdata(:,[8:10])=y(:,[7:9])*r2d;
fdata(:,[11:13])=y(:,[14:16]);
fdata(:,[14:16])=u(:,[2:4]);
[mach,qbar,rho,sos,temp]=atm(y(:,1),y(:,12));
fdata(:,27)=qbar;
fdata(:,28)=mach;
fdata(:,29)=rho;
fdata(:,30)=y(:,12);
fdata(:,34)=u(:,1);
fdata(:,36)=y(:,13);
fdata(:,38)=y(:,20);
fdata(:,[42:44])=y(:,[17:19])*r2d;
%
%  Longitudinal CG position in fraction of MAC, 
%  converted to inches.  
%
fdata(:,45)=c.xcg*cbar*12*ones(npts,1);
fdata(:,48)=mass*ones(npts,1);
fdata(:,49)=ixx*ones(npts,1);
fdata(:,50)=iyy*ones(npts,1);
fdata(:,51)=izz*ones(npts,1);
fdata(:,52)=ixz*ones(npts,1);
%
%  Non-dimensional aerodynamic force and moment coefficients.
%
[CX,CY,CZ,CD,CYw,CL] = compfc(fdata,cbar,bspan,sarea);
[C1,Cm,Cn,phat,qhat,rhat] = compmc(fdata,cbar,bspan,sarea);
fdata(:,[61:66])=[CX,CY,CZ,C1,Cm,Cn];
fdata(:,[67:69])=[CD,CYw,CL];
%
%  Non-dimensional angular rates.
%
fdata(:,71)=phat;
fdata(:,72)=qhat;
fdata(:,73)=rhat;
%
%  Body axis velocity components.
%
fdata(:,74)=fdata(:,2).*cosd(fdata(:,3)).*cosd(fdata(:,4));
fdata(:,75)=fdata(:,2).*sind(fdata(:,3));
fdata(:,76)=fdata(:,2).*cosd(fdata(:,3)).*sind(fdata(:,4));
%
%  Aircraft geometric properties.
%
fdata(:,77)=sarea*ones(npts,1);
fdata(:,78)=bspan*ones(npts,1);
fdata(:,79)=cbar*ones(npts,1);
%
%  Air pressure and temperature.
%
R=1716.49;
press=rho.*(R*temp);
fdata(:,89)=press;        % lbf/ft2
fdata(:,90)=temp-459.67;  % deg F
return
