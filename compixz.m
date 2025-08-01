function Ixz = compixz(eta,Ieta,Ixx,Izz)
%
%  COMPIXZ  Computes the product of inertia from ground test data.
%
%  Usage: Ixz = compixz(eta,Ieta,Ixx,Izz);
%
%  Description:
%
%    Computes the product of inertia from ground test data.
%
%  Input:
%
%    eta = angle from the positive body x axis to 
%          the vertical swing axis pointing upward, 
%          positive clockwise, deg.
%   Ieta = measured inertia about the swing axis, slug-ft2.
%    Ixx = measured inertia about the body x axis, slug-ft2.
%    Izz = measured inertia about the body z axis, slug-ft2.
%
%  Output:
%
%    Ixz = product of inertia, slug-ft2.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      16 Dec 2008 - Created and debugged, EAM.
%      19 Jun 2009 - Added alternate calculation, EAM.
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
%  Product of inertia calculation.
%
etar=eta*pi/180;
ce=cos(etar);
se=sin(etar);
%
%  Expression for eta angle equal to  
%  the angle from the positive body x axis 
%  to the vertical swing axis pointing upward, 
%  positive clockwise, deg.  
%
Ixz=(Ieta - Ixx.*ce.*ce - Izz.*se.*se )./sin(2*etar);
%
%  Expression for eta angle equal to 
%  the angle from the positive x body axis 
%  to the vertical swing axis pointing upward, 
%  positive counter-clockwise, deg.
%
% Ixz=(Ixx.*ce.*ce + Izz.*se.*se - Ieta)./(2*se.*ce);
return
