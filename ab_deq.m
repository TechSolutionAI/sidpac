function xd = ab_deq(u,x,c)
%
%  AB_DEQ  Implements linearized wind-axis kinematic differential equations.  
%
%  Usage: xd = ab_deq(u,x,c);
%
%  Description:
%
%    Computes the wind-axis air flow angle
%    time derivatives using body-axis translational 
%    accelerations, body-axis angular rates, airspeed, 
%    and Euler angles. 
%
%  Input:
%
%    x = state vector, [beta,alpha]', rad.
%    u = input vector, [ax,ay,az,p,q,r,phi,the,psi,vt,(g/vt)*(cos(the)*sin(phi) + ay),(g/vt)*(cos(the)*cos(phi) + az]'.
%    c = vector of constants (not used, included for call compatibility).
%
%  Output:
%
%    xd = velocity component time derivative vector, [betad,alphad]', rad/s.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      21 Oct 2009 - Created and debugged, EAM.
%      28 Mar 2018 - Changed name from abeom.m to ab_deq.m, EAM.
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
%  Constants.
%
% g=32.174;
%
%  beta equation.
%
% betad=u(4)*x(2) - u(6) + (g/u(10))*(cos(u(8))*sin(u(7)) + u(2));
betad=u(4)*x(2) - u(6) + u(11);
%
%  alpha equation.
%
% alphad=u(5) - u(4)*x(1) + (g/u(10))*(cos(u(8))*cos(u(7)) + u(3));
alphad=u(5) - u(4)*x(1) + u(12);
%
xd=[betad,alphad]';
return
