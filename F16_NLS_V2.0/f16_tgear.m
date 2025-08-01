function cpow = f16_tgear(thtl)
%
%  F16_TGEAR  Implements throttle gearing for the F-16 aircraft.  
%
%  Usage: cpow = f16_tgear(thtl);
%
%  Description:
%
%    Implements the throttle gearing for the
%    F-16 aircraft nonlinear simulation.
%
%  Input:
%    
%    thtl = throttle position, fraction of full throttle (0 <= thtl <= 1.0).
%
%  Output:
%
%    cpow = commanded power level, percent of full power  (0 <= cpow <= 100).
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
if thtl<=0.77,
  cpow=64.94*thtl;
else
  cpow=217.38*thtl-117.38;
end
return
