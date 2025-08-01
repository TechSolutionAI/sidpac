%
%  F16_NDSCD_DEMO  Demonstrates finding F-16 nondimensional derivatives using linearization.
%
%  Usage: f16_ndscd_demo;
%
%  Description:
%
%    Demonstrates linearizing the F-16 nonlinear simulation
%    to find nondimensional stability and control derivatives. 
%
%  Input:
%
%    None
%
%  Output:
%
%    Nondimensional stability and control derivatives 
%    from linearizing the F-16 nonlinear simulation
%
%

%
%    Calls:
%      gen_f16_model.m
%      damps.m
%      ndscd.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      13 Sep 2018 - Created and debugged, EAM.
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
fprintf('\n\n F-16 Nondimensional Stability and Control Derivative Demo ')
fprintf('\n\n The header of ac_sim.m defines the F-16 states and controls. ')
fprintf('\n\n Press any key to continue ... '),pause,
fprintf('\n\n'),
help ac_sim,
fprintf(' Press any key to continue ... '),pause,
fprintf('\n\n First, trim the F-16 nonlinear simulation, ')
fprintf('\n then find longitudinal and lateral/directional ')
fprintf('\n linear dynamic models using central finite differences. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
%  Select states and controls for longitudinal short-period linear dynamics 
%  and lateral/directional linear dynamics. 
%
%  Longitudinal short-period linear dynamics.
%
ix=[3,5]';
iu=[2]';
gen_f16_model
A,B,damps(A);
%
%  Scale the B matrix so that the nondimensional control derivatives
%  will be per radian. 
%
r2d=180/pi;
Alon=A;Blon=B*r2d;
%
%  Find longitudinal nondimensional derivatives
%  from the linearized F-16 nonlinear simulation results. 
%
fprintf('\n Find nondimensional longitudinal derivatives ')
fprintf('\n from the longitudinal linear system matrices. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
plon = ndscd(Alon,Blon,c,1);
fprintf(' Press any key to continue ... '),pause,
%
%  Lateral/directional linear dynamics.
%
ix=[2,4,6,7]';
iu=[3,4]';
gen_f16_model
A,B,damps(A);
%
%  Scale the B matrix so that the nondimensional control derivatives
%  will be per radian. 
%
Alat=A;Blat=B*r2d;
%
%  Find lateral/directional nondimensional derivatives
%  from the linearized F-16 nonlinear simulation results. 
%
fprintf('\n Find nondimensional lateral/directional derivatives ')
fprintf('\n from the lateral/directional linear system matrices. ')
fprintf('\n\n Press any key to continue ... '),pause,
%
plat = ndscd(Alat,Blat,c,0);
fprintf(' End of demonstration \n\n'),
return
