function c = f16_props
%
%  F16_PROPS  Defines F-16 mass and geometry properties.  
%
%  Usage: c = f16_props;
%
%  Description:
%
%    Defines mass and geometry properties for the F-16 nonlinear simulation.
%
%  Inputs:
%    
%    None
%
%  Outputs:
%
%    c = c.c(1) through c.c(9) = inertia constants.
%        c.c vector elements are:
%          c(1) = ((iyy-izz)*izz - ixz^2)/gam    ;    gam=ixx*izz-ixz^2
%          c(2) = (ixx-iyy+izz)*ixz/gam
%          c(3) = izz/gam
%          c(4) = ixz/gam
%          c(5) = (izz-ixx)/iyy
%          c(6) = ixz/iyy
%          c(7) = 1.0/iyy
%          c(8) = (ixx*(ixx-iyy) + ixz^2)/gam
%          c(9) = ixx/gam
%        c.mass  = aircraft mass, slugs.
%        c.xcg   = longitudinal CG location,
%                  distance normalized by the MAC.
%        c.xcgr  = reference longitudinal CG location,
%                  distance normalized by the MAC.
%        c.heng  = angular momentum for rotating mass
%                  of the propulsion system.
%        c.sarea = wing reference area, ft2.
%        c.bspan = wing span, ft.
%        c.cbar  = wing MAC, ft.
%        c.lim   = array of hard limits for the controls.
%        c.ac    = name of the aircraft.
%

%
%    Calls:
%      None
%      
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Nov 2006 - Created and debugged, EAM.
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
g=32.174;
%
%  Mass/inertia.
%
c.mass=20500.0/g;     % slug
ixx=9496.0;           % slug-ft2
iyy=55814.0;          % slug-ft2
izz=63100.0;          % slug-ft2
ixz=982.0;            % slug-ft2
c.heng=160;           % slug-ft2/s
gam=ixx*izz-ixz*ixz;
c.c=zeros(9,1);
c.c(1)=((iyy-izz)*izz-ixz*ixz)/gam;
c.c(2)=(ixx-iyy+izz)*ixz/gam;
c.c(3)=izz/gam;
c.c(4)=ixz/gam;
c.c(5)=(izz-ixx)/iyy;
c.c(6)=ixz/iyy;
c.c(7)=1.0/iyy;
c.c(8)=(ixx*(ixx-iyy)+ixz*ixz)/gam;
c.c(9)=ixx/gam;
%
%  Geometry.
%
c.sarea=300;          % ft2
c.bspan=30;           % ft
c.cbar=11.32;         % ft
%
%  CG location.
%
c.xcgr=0.35;          % fraction of cbar
c.xcg=0.25;           % fraction of cbar
%
%  Control hard limits.
%
%  Throttle, fraction of full throttle.
%
c.lim(1,:)=[0,1];
%
%  Stabilator, deg.
%
c.lim(2,:)=[-25,25];
%
%  Aileron, deg.
%
c.lim(3,:)=[-21.5,21.5];
%
%  Rudder, deg.
%
c.lim(4,:)=[-30,30];
%
%  Aircraft name.
%
c.ac='f16';
return
