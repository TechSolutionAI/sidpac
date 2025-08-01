function [axc,ayc,azc,xcg,ycg,zcg,aa,av] = accel_cor(fdata,axloc,ayloc,azloc,lmean,lrfo,axchnl,aychnl,azchnl)
%
%  ACCEL_COR  Corrects translational accelerometer measurements to the aircraft CG.  
%
%  Usage: [axc,ayc,azc,xcg,ycg,zcg,aa,av] = accel_cor(fdata,axloc,ayloc,azloc,lmean,lrfo,axchnl,aychnl,azchnl);
%
%  Description:
%
%    Corrects acceleration measurements from X, Y, and Z 
%    accelerometers, located at axloc, ayloc, and azloc, 
%    to the aircraft center of gravity.  Smoothed numerical 
%    differentiation of the angular rates is used to minimize
%    additional measurement noise on the corrected acceleration measurements.  
%    Input lmean indicates whether or not to use mean values of the 
%    CG position for the corrections.  Input lrfo specifies
%    the reference frame orientation for the position measurements.
%    Inputs axchnl, aychnl, and azchnl indicate the column  
%    numbers in fdata containing the ax, ay, and az sensor data, respectively.  
%    Inputs lmean, lrfo, axchnl, aychnl, and azchnl are optional.
%
%  Input:
%    
%    fdata = flight test data array in standard configuration.
%    axloc = [X Y Z] position of the X accelerometer, in.
%    ayloc = [X Y Z] position of the Y accelerometer, in.
%    azloc = [X Y Z] position of the Z accelerometer, in.
%    lmean = flag indicating use of mean CG position:
%            = 1 to use mean CG 
%            = 0 to use time-varying CG (default)
%     lrfo = flag indicating the orientation of the reference frame 
%            used to specify the locations of the CG and the reference point (RP):
%            = 0 for  +X = aft,  +Y = right,  +Z = up  [FS BL WL] (default)
%            = 1 for  +X = fwd,  +Y = right,  +Z = down
%   axchnl = fdata column containing measured ax sensor data (default=56).
%   aychnl = fdata column containing measured ay sensor data (default=57).
%   azchnl = fdata column containing measured az sensor data (default=58).
%
%  Output:
%
%      axc = X acceleration measurement, corrected to the CG, g.
%      ayc = Y acceleration measurement, corrected to the CG, g.
%      azc = Z acceleration measurement, corrected to the CG, g.
%      xcg = X CG position, in.
%      ycg = Y CG position, in.
%      zcg = Z CG position, in.
%       aa = matrix of angular accelerations = [pdot,qdot,rdot], rad/s2.
%       av = matrix of angular velocities = [p,q,r], rad/s.
%

%
%    Calls:
%      deriv.m
%      lsmep.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      27 Jan 2001 - Created and debugged, EAM.
%      25 Sep 2007 - Updated comments, allowed scalar X,Y,Z locations,
%                    added mean CG option, EAM.
%      14 Nov 2007 - Added alternate equivalent calculation, commented out, EAM.
%      17 Nov 2009 - Replaced xsmep with lsmep, EAM.
%      24 May 2012 - Added inputs for ax, ay, and az sensor data column numbers in fdata, EAM.
%      28 Jul 2013 - Corrected default channel numbers for ax, ay, and az, EAM.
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
g=32.174;
d2r=pi/180;
itf=1/12;
%
%  Default sensor data columns in fdata.
%
if nargin < 9 || isempty(azchnl)
  azchnl=58;
end
if nargin < 8 || isempty(aychnl)
  aychnl=57;
end
if nargin < 7 || isempty(axchnl)
  axchnl=56;
end
%
%  Use [FS BL WL] orientation by default.
%
if nargin < 6 || isempty(lrfo)
  lrfo=0;
end
%
%  Use variable CG location by default.
%
if nargin < 5 || isempty(lmean)
  lmean=0;
end
%
if lmean==1
  xcg=mean(fdata(:,45))*ones(npts,1);
  ycg=mean(fdata(:,46))*ones(npts,1);
  zcg=mean(fdata(:,47))*ones(npts,1);
else
  xcg=fdata(:,45);
  ycg=fdata(:,46);
  zcg=fdata(:,47);
end
t=fdata(:,1);
t=t-t(1)*ones(npts,1);
dt=t(2)-t(1);
%
%  Allow single sensor location for sensors on all three axes.  
%
if isempty(ayloc)
  ayloc=axloc;
end
if isempty(azloc)
  azloc=axloc;
end
%
%  When using [FS WL BL], apply negative signs for 
%  the x and z displacements because
%  fuselage station and water line positive directions
%  are opposite the X and Z vehicle body axes.  
%
if lrfo==0
  axx=-(axloc(1)*ones(npts,1)-xcg)*itf;
  axy=(axloc(2)*ones(npts,1)-ycg)*itf;
  axz=-(axloc(3)*ones(npts,1)-zcg)*itf;
  ayx=-(ayloc(1)*ones(npts,1)-xcg)*itf;
  ayy=(ayloc(2)*ones(npts,1)-ycg)*itf;
  ayz=-(ayloc(3)*ones(npts,1)-zcg)*itf;
  azx=-(azloc(1)*ones(npts,1)-xcg)*itf;
  azy=(azloc(2)*ones(npts,1)-ycg)*itf;
  azz=-(azloc(3)*ones(npts,1)-zcg)*itf;
%
%   cg2ax = [-(axloc(1)*ones(npts,1)-xcg),(axloc(2)*ones(npts,1)-ycg),-(axloc(3)*ones(npts,1)-zcg)]*itf;
%   cg2ay = [-(ayloc(1)*ones(npts,1)-xcg),(ayloc(2)*ones(npts,1)-ycg),-(ayloc(3)*ones(npts,1)-zcg)]*itf;
%   cg2az = [-(azloc(1)*ones(npts,1)-xcg),(azloc(2)*ones(npts,1)-ycg),-(azloc(3)*ones(npts,1)-zcg)]*itf;
else
  axx=(axloc(1)*ones(npts,1)-xcg)*itf;
  axy=(axloc(2)*ones(npts,1)-ycg)*itf;
  axz=(axloc(3)*ones(npts,1)-zcg)*itf;
  ayx=(ayloc(1)*ones(npts,1)-xcg)*itf;
  ayy=(ayloc(2)*ones(npts,1)-ycg)*itf;
  ayz=(ayloc(3)*ones(npts,1)-zcg)*itf;
  azx=(azloc(1)*ones(npts,1)-xcg)*itf;
  azy=(azloc(2)*ones(npts,1)-ycg)*itf;
  azz=(azloc(3)*ones(npts,1)-zcg)*itf;
%
%   cg2ax = [(axloc(1)*ones(npts,1)-xcg),(axloc(2)*ones(npts,1)-ycg),(axloc(3)*ones(npts,1)-zcg)]*itf;
%   cg2ay = [(ayloc(1)*ones(npts,1)-xcg),(ayloc(2)*ones(npts,1)-ycg),(ayloc(3)*ones(npts,1)-zcg)]*itf;
%   cg2az = [(azloc(1)*ones(npts,1)-xcg),(azloc(2)*ones(npts,1)-ycg),(azloc(3)*ones(npts,1)-zcg)]*itf;
end
%
%  Numerically differentiate the angular rate data, if necessary.
%
av=fdata(:,[5:7])*d2r;
%
if sum(rms(fdata(:,[42:44])))~=0
  aa=fdata(:,[42:44])*d2r;
else
%
%  Smooth numerical differentiation of the angular rates.
%
  aa=deriv(av,dt);
%
%  Smooth endpoints.
%
  aa=lsmep(aa);
end
%
%  Implement the position correction for the
%  accelerometer measurements. 
%
axc=g*fdata(:,axchnl) ...
    +(av(:,2).^2+av(:,3).^2).*axx ...
    -(av(:,1).*av(:,2)-aa(:,3)).*axy ...
    -(av(:,1).*av(:,3)+aa(:,2)).*axz;
axc=axc/g;
%
% ax_cor = (cross(av,cross(av,cg2ax)) + cross(aa,cg2ax))./g;
% axc = fdata(:,axchnl) - ax_cor(:,1);
%
ayc=g*fdata(:,aychnl) ...
    +(av(:,1).^2+av(:,3).^2).*ayy ...
    -(av(:,1).*av(:,2)+aa(:,3)).*ayx ...
    -(av(:,2).*av(:,3)-aa(:,1)).*ayz;
ayc=ayc/g;
%
% ay_cor = (cross(av,cross(av,cg2ay)) + cross(aa,cg2ay))./g;
% ayc = fdata(:,aychnl) - ay_cor(:,2);
%
azc=g*fdata(:,azchnl) ...
    +(av(:,2).^2+av(:,1).^2).*azz ...
    -(av(:,1).*av(:,3)-aa(:,2)).*azx ...
    -(av(:,2).*av(:,3)+aa(:,1)).*azy;
azc=azc/g;
%
% az_cor = (cross(av,cross(av,cg2az)) + cross(aa,cg2az))./g;
% azc = fdata(:,azchnl) - az_cor(:,3);
%
return
