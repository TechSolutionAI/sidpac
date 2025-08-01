function [talpha,aphi] = ba2tp(beta,alpha)
%
%  BA2TP  Convert beta and alpha to total alpha and aerodynamic phi.
%
%  Usage: [talpha,aphi] = ba2tp(beta,alpha);
%
%  Description:
%
%     
%    Computes total angle of attack talpha and aerodynamic clock angle aphi  
%    from sideslip angle beta and angle of attack alpha, 
%    using trigonometric relationships.  
%    This routine works for scalars or vectors.  
%
%  Input:
%    
%      beta = sideslip angle, deg.
%     alpha = angle of attack, deg.
%
%  Output:
%
%    talpha = total angle of attack, deg.
%      aphi = aerodynamic clock angle, deg.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Nov 2014 - Created and debugged, EAM.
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
%  Conversion from talpha and aphi to alpha and beta. 
%
vy=sind(beta);
vz=cosd(beta).*sind(alpha);
d=sqrt(vy.*vy + vz.*vz);
talpha=asind(d);
aphi=atan2d(vy,vz);
return
