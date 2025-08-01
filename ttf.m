function [y,x,num,den] = ttf(p,u,t,x0,c)
%
%  TTF  Time-domain transfer function model.  
%
%  Usage: [y,x,num,den] = ttf(p,u,t,x0,c);
%
%  Description:
%
%    General SISO transfer function model
%    in the time domain.
%
%  Input:
%
%    p = parameter vector.
%    u = input vector time history.
%    t = time vector, s.
%   x0 = initial state vector (optional, default = 0).
%    c = model structure constants:
%        c.nord = numerator order.
%        c.dord = denominator order.
%        c.tau  = input time delay (optional, default = 0).
%
%  Output
%
%     y = model output vector.
%     x = model state vector time history.
%   num = transfer function numerator polynomial coefficients.
%   den = transfer function denominator polynomial coefficients.
%

%
%    Calls:
%      cvec.m
%      tfsim.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      14 Jan 2010 - Created and debugged, EAM.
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
nord=c.nord;
dord=c.dord;
%
%  Use default initial conditions unless input x0 is legal. 
%
if nargin < 4 || isempty(x0) || length(cvec(x0))~=dord
  x0=zeros(dord,1);
end
den=[1,p(1:dord)'];
num=p(dord+1:dord+nord+1)';
if isfield(c,'tau')
  tau=c.tau;
else
  tau=0;
end
[y,x]=tfsim(num,den,tau,u,t,x0);
return
