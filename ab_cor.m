function [alpha,beta] = ab_cor(fdata,aloc,bloc,lmean,lrfo,achnl,bchnl)
%
%  AB_COR  Corrects angle of attack and sideslip angle measurements to the aircraft CG. 
%
%  Usage: [alpha,beta] = ab_cor(fdata,aloc,bloc,lmean,lrfo,achnl,bchnl);
%
%  Description:
%
%    Corrects angle of attack (alpha) and sideslip angle (beta) measurements 
%    from sensors located at aloc and bloc, to the aircraft 
%    center of gravity (CG) location.  Input lmean indicates whether 
%    or not to use mean values of the CG position for the corrections.  
%    Input lrfo specifies the reference frame orientation for the 
%    position measurements.  Inputs achnl and bchnl indicate the column  
%    numbers in fdata containing the alpha and beta sensor data, respectively.  
%    Inputs lmean, lrfo, achnl, and bchnl are optional.  
%
%  Input:
%    
%    fdata = flight test data array in standard configuration.
%     aloc = [X Y Z] position of the alpha sensor, in.
%     bloc = [X Y Z] position of the beta sensor, in.
%    lmean = flag indicating use of mean CG position:
%            = 1 to use mean CG 
%            = 0 to use time-varying CG (default)
%     lrfo = flag indicating the orientation of the reference frame 
%            used to specify the locations of the CG and the reference point (RP):
%            = 0 for  +X = aft,  +Y = right,  +Z = up  [FS BL WL] (default)
%            = 1 for  +X = fwd,  +Y = right,  +Z = down
%    achnl = fdata column containing measured alpha sensor data (default=81).
%    bchnl = fdata column containing measured beta sensor data (default=80).
%
%  Output:
%
%    alpha = angle of attack measurement, corrected to the CG, deg.
%     beta = sideslip angle measurement, corrected to the CG, deg.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Mar 2003 - Created and debugged, EAM.
%      24 Apr 2007 - Updated inputs to be consistent with accel_cor.m, EAM.
%      15 Nov 2007 - Updated inputs to be consistent with accel_cor.m, EAM.
%      24 May 2012 - Added inputs for alpha and beta sensor data column numbers in fdata, EAM.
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
r2d=180/pi;
d2r=pi/180;
i2f=1/12;
%
%  Default sensor data columns in fdata.
%
if nargin < 7 || isempty(bchnl)
  bchnl=80;
end
if nargin < 6 || isempty(achnl)
  achnl=81;
end
%
%  Use [FS BL WL] orientation by default.
%
if nargin < 5 || isempty(lrfo)
  lrfo=0;
end
%
%  Use variable CG location by default.
%
if nargin < 4 || isempty(lmean)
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
%
%  Implement the position corrections for the
%  angle of attack and sideslip angle measurements
%  due to vehicle rotation.
%
%  When using [FS WL BL], apply negative signs for 
%  the x and z displacements because
%  fuselage station and water line positive directions
%  are opposite the X and Z vehicle body axes.  
%
if lrfo==0
  adx=-(aloc(1)*ones(npts,1)-xcg)*i2f;
  ady=(aloc(2)*ones(npts,1)-ycg)*i2f;
  adz=-(aloc(3)*ones(npts,1)-zcg)*i2f;
  bdx=-(bloc(1)*ones(npts,1)-xcg)*i2f;
  bdy=(bloc(2)*ones(npts,1)-ycg)*i2f;
  bdz=-(bloc(3)*ones(npts,1)-zcg)*i2f;
else
  adx=(aloc(1)*ones(npts,1)-xcg)*i2f;
  ady=(aloc(2)*ones(npts,1)-ycg)*i2f;
  adz=(aloc(3)*ones(npts,1)-zcg)*i2f;
  bdx=(bloc(1)*ones(npts,1)-xcg)*i2f;
  bdy=(bloc(2)*ones(npts,1)-ycg)*i2f;
  bdz=(bloc(3)*ones(npts,1)-zcg)*i2f;
end
%
vt=fdata(:,2);
av=fdata(:,[5:7])*d2r;
%
%  Angle of attack correction for vehicle rotation.
%
alpha=fdata(:,achnl) - r2d*(av(:,1).*ady - av(:,2).*adx)./vt;
%
%  Sideslip angle correction for vehicle rotation.
%
beta=fdata(:,bchnl) - r2d*(av(:,3).*bdx - av(:,1).*bdz)./vt;
return
