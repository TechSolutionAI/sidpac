function [y,x,A,B,C,D] = tlonss(p,u,t,x0,c)
%
%  TLONSS  Time-domain longitudinal state-space model.  
%
%  Usage: [y,x,A,B,C,D] = tlonss(p,u,t,x0,c);
%
%  Description:
%
%    Model file for longitudinal state-space
%    dynamic model in the time domain. 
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
%      11 May 1995 - Created and debugged, EAM.
%      03 Feb 2006 - Changed c(1) definition, EAM.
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

%
%  Longitudinal short period approximation.
%
A=[p(1),p(2);...
   p(5),p(6)];
B=[p(3),p(4);...
   p(7),p(8)];
[ns,ni]=size(B);
C=eye(2,2);
[no,ns]=size(C);
D=zeros(no,ni);
%
%  Add vertical accelerometer output.
%
C=[C;[p(1),p(2)-1]*c.vog];
D=[D;[p(3)*c.vog,p(9)]];
[y,x]=lsims(A,B,C,D,u,t,x0);
return
