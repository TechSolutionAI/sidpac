function rtau = f16_rtau(dp)
%
%  F16_RTAU  Computes thrust lag reciprocal time constant for the F-16 aircraft.
%
%  Usage: rtau = f16_rtau(dp);
%
%  Description:
%
%    Computes the reciprocal time constant 
%    for a first-order thrust lag in the
%    F-16 aircraft nonlinear simulation.  
%
%  Input:
%    
%     dp = difference between commanded and 
%          actual power level = pc-pa, percent.
%
%  Output:
%
%   rtau = reciprocal time constant for the thrust lag, 1/s.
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
if dp<=25.0
  rtau=1.0;
else
  if dp>=50.0
    rtau=0.1;
  else
    rtau=1.9-0.036*dp;
  end
end
return
