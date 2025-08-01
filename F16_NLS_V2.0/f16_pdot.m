function pdot = f16_pdot(pa,pc)
%
%  F16_PDOT  Computes the rate of change in power level for the F-16 aircraft.
%
%  Usage: pdot = f16_pdot(pa,pc);
%
%  Description:
%
%    Computes the rate of change in power level, 
%    using a first order lag, for the F-16 aircraft
%    nonlinear simulation.  
%
%  Input:
%    
%     pa = actual power level, percent.
%     pc = commanded power level, percent.  
%
%  Output:
%
%   pdot = rate of change of power level, percent/s.
%

%
%    Calls:
%      f16_rtau.m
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
if pc>=50.0
  if pa>=50.0
    pi=pc;
    rtau=5.0;
  else
    pi=60.0;
    rtau=f16_rtau(pi-pa);
  end
else
  if pa>=50.0
    pi=40.0;
    rtau=5.0;
  else
    pi=pc;
    rtau=f16_rtau(pi-pa);
  end
end
pdot=rtau*(pi-pa);
return
