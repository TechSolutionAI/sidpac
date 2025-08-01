%
%  F16_SETUP  Generates data tables for the F-16 aircraft.  
%
%  Usage: f16_setup;
%
%  Description:
%
%    Generates the data tables for 
%    the F-16 nonlinear simulation.  
%
%  Input:
%
%    None
%
%  Output:
%
%    CXO = body-axis X aerodynamic force, basic term. 
%    CZO = body-axis Z aerodynamic force, basic term.
%    CMO = body-axis aerodynamic pitching moment, basic term. 
%    CLO = body-axis aerodynamic rolling moment, basic term.
%    CNO = body-axis aerodynamic yawing moment, basic term. 
%   DDER = damping derivatives = [CXq CYr CYp CZq Clr Clp Cmq Cnr Cnp].
%   DLDA = change in rolling moment due to aileron deflection.
%   DLDR = change in rolling moment due to rudder deflection.
%   DNDA = change in yawing moment due to aileron deflection.
%   DNDR = change in yawing moment due to rudder deflection.
%
%    IDP = idle power data.
%    MLP = mil power data.
%    MXP = max power data. 
%

%
%    Calls:
%      f16_aero_setup.m
%      f16_engine_setup.m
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

%
%  Aerodynamic data.
%
f16_aero_setup;
%
%  Engine data.
%
f16_engine_setup;
return
