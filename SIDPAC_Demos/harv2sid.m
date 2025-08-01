function [fdata_sid,fds] = harv2sid(fdata)
%
%  HARV2SID  Converts flight data for F-18 HARV to standard SIDPAC format.
%
%  Usage: [fdata_sid,fds] = harv2sid(fdata);
%
%  Description:
%
%    Converts standard fdata array for F-18 HARV
%    flight tests to the standard SIDPAC configuration.
%
%  Input:
%    
%      fdata = flight test data array in F-18 HARV standard configuration.
%
%  Output:
%
%    fdata_sid = flight test data array in SIDPAC standard configuration.
%          fds = flight data structure in standard configuration.
%

%
%    Calls:
%      fds_init.m
%      deriv.m
%      smoo.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      15 Oct 2000 - Created and debugged, EAM.
%      27 Jan 2001 - Added channels, added smoothed angular 
%                    accelerations and non-dimensional angular rates, EAM.
%      24 Feb 2001 - Corrected control surface labels, EAM.
%      01 Jan 2006 - Changed output to fds, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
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
sarea=400.0;
bspan=37.42;
cbar=11.52;
d2r=pi/180.0;
t=fdata(:,1);
dt=t(2)-t(1);
[npts,n]=size(fdata);
fdata_sid=zeros(npts,90);
%
%  Aircraft state variables.
%
fdata_sid(:,[1:10])=fdata(:,[1:10]);
%
%  Check for acceleration in ft/s2. 
%
if abs(mean(fdata([1:10],50))) > 10.0
  fdata_sid(:,[11:13])=fdata(:,[48:50])/g;
else
  fdata_sid(:,[11:13])=fdata(:,[48:50]);
end
%
%  Control surface deflections.
%
fdata_sid(:,[14:24])=fdata(:,[14:24]);
%
%  Dynamic pressure, Mach number, air density and altitude.
%
fdata_sid(:,27)=fdata(:,27);
fdata_sid(:,28)=fdata(:,25);
fdata_sid(:,29)=fdata(:,28);
fdata_sid(:,30)=fdata(:,26);
%
%  Check for later version of fdata.
%
if n>=63
  fdata_sid(:,[31:33])=fdata(:,[61:63]);
end
%
%  Throttle setting and thrust.
%
fdata_sid(:,[34:35])=fdata(:,[32:33]);
fdata_sid(:,[38:39])=fdata(:,[34:35]);
%
%  Angular accelerations.
%
fdata_sid(:,[42:44])=fdata(:,[37:39]);
%
%  c.g. position.
%
fdata_sid(:,[45:47])=fdata(:,[52:54]);
%
%  Mass properties.
%
fdata_sid(:,48)=fdata(:,51)/g;
fdata_sid(:,[49:52])=fdata(:,[55:58]);
%
%  Raw accelerometer measurements.
%
fdata_sid(:,[53:55])=fdata(:,[11:13]);
%
%  Use smoothed numerically differentiated angular 
%  rates for the angular accelerations.  
%
% fprintf('\n\n\nFor the angular acceleration smoothing: \n')
% avs=smoo(fdata_sid(:,[5:7]),t,2.0);
% aa=deriv(avs,dt);
% fdata_sid(:,[42:44])=aa;
%
%  Alpha and beta time derivatives. 
%
% fprintf('\n\n\nFor the alpha derivative smoothing: \n')
% alfs=smoo(fdata_sid(:,4),t,2.0);
alfd=deriv(fdata_sid(:,4),dt);
fdata_sid(:,56)=alfd;
% fprintf('\n\n\nFor the beta derivative smoothing: \n')
% betas=smoo(fdata_sid(:,3),t,2.0);
betad=deriv(fdata_sid(:,3),dt);
fdata_sid(:,57)=betad;
%
%  Thrust vectoring.
%
fdata_sid(:,[58:60])=fdata(:,[43:45]);
%
%  Nondimensional angular rates.
%
% fdata_sid(:,71)=fdata_sid(:,5)*d2r*bspan./(2*fdata_sid(:,2));
% fdata_sid(:,72)=fdata_sid(:,6)*d2r*cbar./(2*fdata_sid(:,2));
% fdata_sid(:,73)=fdata_sid(:,7)*d2r*bspan./(2*fdata_sid(:,2));
%
%  Body-axis velocity components. 
%
fdata_sid(:,74)=fdata_sid(:,2).*cosd(fdata_sid(:,3)).*cosd(fdata_sid(:,4));
fdata_sid(:,75)=fdata_sid(:,2).*sind(fdata_sid(:,3)).*cosd(fdata_sid(:,4));
fdata_sid(:,76)=fdata_sid(:,2).*cosd(fdata_sid(:,3)).*sind(fdata_sid(:,4));
%
%  Aircraft geometry.
%
fdata_sid(:,77)=sarea*ones(npts,1);
fdata_sid(:,78)=bspan*ones(npts,1);
fdata_sid(:,79)=cbar*ones(npts,1);
%
%  Initialize the flight data structure.
%
fds=fds_init;
%
%  Correct the default controls. 
%
fds.vardesc{14}='  stabilator  (deg) ';
fds.varlab{14}='  stab ';
fds.varunits{14}=' (deg) ';
%
fds.vardesc{17}='  le flap  (deg) ';
fds.varlab{17}='  lef ';
fds.varunits{17}=' (deg) ';
%
fds.vardesc{18}='  te flap  (deg) ';
fds.varlab{18}='  tef ';
fds.varunits{18}=' (deg) ';
%
fds.vardesc{19}='  differential tail  (deg) ';
fds.varlab{19}='  dtail ';
fds.varunits{19}=' (deg) ';
%
%  Throttle position and thrust.
%
fds.vardesc{34}='  left pla  (deg) ';
fds.varlab{34}='  plal ';
fds.varunits{34}=' (deg) ';
%
fds.vardesc{35}='  right pla  (deg) ';
fds.varlab{35}='  plar ';
fds.varunits{35}=' (deg) ';
%
fds.vardesc{38}='  left thrust  (lbf) ';
fds.varlab{38}='  thrustl ';
fds.varunits{38}=' (lbf) ';
%
fds.vardesc{39}='  right thrust  (lbf) ';
fds.varlab{39}='  thrustr ';
fds.varunits{39}=' (lbf) ';
%
%  Aircraft geometry.
%
fds.sarea=400;
fds.bspan=37.42;
fds.cbar=11.52;
return
