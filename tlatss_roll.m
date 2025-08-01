function [y,x,A,B,C,D] = tlatss_roll(p,u,t,x0,c)
%
%  TLATSS_ROLL  Time-domain lateral state-space roll mode model.  
%
%  Usage: [y,x,A,B,C,D] = tlatss_roll(p,u,t,x0,c);
%
%  Description:
%
%    Dynamic model for time-domain state space roll mode. 
%
%  Input:
%
%    p = parameter vector.
%    u = input vector or matrix.
%    t = time vector, s.
%   x0 = initial state vector.
%    c = vector of constants.
%
%  Output:
%
%         y = model output vector or matrix time history.
%         x = model state vector or matrix time history.
%   A,B,C,D = system matrices.
%
%

%
%    Calls:
%      lsims.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      10 Aug 2005 - Created and debugged, EAM.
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
A=[p(1)];
B=[p(2)];
C=[1];
D=[0];
[y,x]=lsims(A,B,C,D,u,t,x0);
return
