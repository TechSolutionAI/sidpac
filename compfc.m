function [CX,CY,CZ,CD,CYw,CL,CT,phat,qhat,rhat] = compfc(fdata,cbar,bspan,sarea)
%
%  COMPFC  Computes non-dimensional force coefficients.
%
%  Usage: [CX,CY,CZ,CD,CYw,CL,CT,phat,qhat,rhat] = compfc(fdata,cbar,bspan,sarea);
%
%  Description:
%
%    Computes the non-dimensional force coefficients 
%    and non-dimensional angular rates based
%    on measured flight data from input data array fdata.
%    Inputs cbar, bspan, and sarea can be omitted if
%    fdata contains this information.  
%
%  Input:
%    
%    fdata = flight data array in standard configuration.
%     cbar = wing mean aerodynamic chord, ft.
%    bspan = wing span, ft.
%    sarea = wing area, ft2.
%
%  Output:
%
%       CX = non-dimensional body-axis X coefficient.
%       CY = non-dimensional body-axis Y coefficient.
%       CZ = non-dimensional body-axis Z coefficient.
%       CD = non-dimensional stability-axis drag coefficient.
%      CYw = non-dimensional wind-axis side force coefficient.
%       CL = non-dimensional stability-axis lift coefficient.
%       CT = non-dimensional thrust coefficient.
%     phat = non-dimensional roll rate.
%     qhat = non-dimensional pitch rate.
%     rhat = non-dimensional yaw rate.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Jan 2000 - Created and debugged, EAM.
%      07 Sep 2001 - Modified to include time-varying mass, EAM.
%      12 Jul 2002 - Made geometry inputs optional, EAM.
%      15 Sep 2004 - Added error checks for airspeed and qbar, EAM.
%      30 May 2006 - Corrected CD and CL descriptive comments, EAM.
%      08 Jan 2015 - Corrected CT and CX calculations, EAM.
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
d2r=pi/180;
g=32.174;
if nargin < 4 || isempty(sarea)
  sarea=fdata(1,77);
end
if nargin < 3 || isempty(bspan)
  bspan=fdata(1,78);
end
if nargin < 2 || isempty(cbar)
  cbar=fdata(1,79);
end
if ((sarea <=0) || (bspan <= 0) || (cbar <= 0))
  error('Geometry input error in compfc.m')
end
if (norm(fdata(:,2))==0)
  error('Zero airspeed error in compfc.m')
end
if (norm(fdata(:,27))==0)
  error('Zero qbar error in compfc.m')
end
qbars=sarea*fdata(:,27);
mass=fdata(:,48);
T=fdata(:,38);
CT=T./qbars;
CX=(g*mass.*fdata(:,11)-T)./qbars;
CY=g*mass.*fdata(:,12)./qbars;
CZ=g*mass.*fdata(:,13)./qbars;
alfa=fdata(:,4)*d2r;
beta=fdata(:,3)*d2r;
CD=-CX.*cos(alfa) - CZ.*sin(alfa);
CL=CX.*sin(alfa) - CZ.*cos(alfa);
% CDw=CD.*cos(beta) - CY.*sin(beta);
CYw=CY.*cos(beta) + CD.*sin(beta);
% phat=fdata(:,5)*d2r*bspan./(2*fdata(:,2));
% qhat=fdata(:,6)*d2r*cbar./(2*fdata(:,2));
% rhat=fdata(:,7)*d2r*bspan./(2*fdata(:,2));
phat=fdata(:,5)*d2r*bspan./(2*mean(fdata(:,2)));
qhat=fdata(:,6)*d2r*cbar./(2*mean(fdata(:,2)));
rhat=fdata(:,7)*d2r*bspan./(2*mean(fdata(:,2)));
return
