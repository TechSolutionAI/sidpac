function [y,x,A,B,C,D] = tnlonss(p,u,t,x0,c)
%
%  TNLONSS  Time-domain longitudinal state-space model using non-dimensional parameters.  
%
%  Usage: [y,x,A,B,C,D] = tnlonss(p,u,t,x0,c);
%
%  Description:
%
%    Non-dimensional longitudinal state-space dynamic model 
%    in the time domain.  This m-file is used for 
%    output-error parameter estimation and simulation.  
%
%  Input:
%
%    p = parameter vector.
%    u = input vector or matrix.
%    t = time vector.
%   x0 = initial state vector.
%    c = vector or data structure of constants.
%
%  Output:
%
%         y = model output vector or matrix time history.
%         x = model state vector or matrix time history.
%   A,B,C,D = system matrices.
%

%
%    Calls:
%      lsims.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      30 Nov 2004 - Created and debugged, EAM.
%      09 Jun 2006 - Standardized constants, EAM.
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
g=32.174;
%
%  Longitudinal short period approximation.
%
k1=c.qs/(c.mass*c.vo);
k2=c.qsc*c.ci(7);
k3=c.qs/(c.mass*g);
A=[k1*p(1),k1*c.c2v*p(2)+1;...
   k2*[p(5),c.c2v*p(6)]];
B=[k1*p(3);...
   k2*p(7)];
%
%  Include bias terms.
%
B=[B,[k1*p(4),k2*p(8)]'];
%
%  Output matrices.
%
C=[1,0;...
   0,1;...
   k3*p(1),k3*c.c2v*p(2)];
D=[0,0;...
   0,0;...
   k3*p(3),p(9)];
[y,x]=lsims(A,B,C,D,u,t,x0);
return
