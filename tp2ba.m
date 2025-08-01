function [beta,alpha] = tp2ba(talpha,aphi)
%
%  TP2BA  Convert total alpha and aerodynamic phi to alpha and beta.
%
%  Usage: [beta,alpha] = tp2ba(talpha,aphi);
%
%  Description:
%
%    Computes sideslip angle beta and angle of attack alpha 
%    from total angle of attack talpha and aerodynamic clock angle aphi, 
%    using trigonometric relationships.  
%    This routine works for scalars or vectors.  
%
%  Input:
%    
%    talpha = total angle of attack, deg.
%      aphi = aerodynamic clock angle, deg.
%
%  Output:
%
%      beta = sideslip angle, deg.
%     alpha = angle of attack, deg.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Nov 2014 - Created and debugged, EAM.
%      07 Apr 2016 - Changed name from afa_cnv.m to tp2ba.m, EAM.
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
beta=asind(sind(talpha).*sind(aphi));
alpha=atand(tand(talpha).*cosd(aphi));
return
