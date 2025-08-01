function [y,x] = lsims(A,B,C,D,u,t,x0,c,uopt,iopt)
%
%  LSIMS  Numerically integrates state-space model differential equations.  
%
%  Usage: [y,x] = lsims(A,B,C,D,u,t,x0,c,uopt,iopt);
%
%  Description:
%
%    Integrates the differential equations:
%
%      dx/dt = A*x + B*u
%
%    and computes the outputs y from:
%
%      y=C*x + D*u
%
%    using numerical integration.  This is a SIDPAC functional equivalent
%    of the lsim.m function in the MATLAB control systems toolbox.  
%
%  Input:
%    
%    A,B,C,D = system matrices.
%          u = control vector time history.
%          t = time vector.
%         x0 = state vector initial condition (optional, default=0).
%          c = vector of inertia constants (optional, default=0).
%       uopt = input treatment flag (optional):
%              0 for zero order hold input (recommended for square wave inputs)
%              1 for linear interpolation input (default)
%       iopt = integrator flag (optional):
%              0 for third-order Adams-Bashforth 
%              1 for second-order Runge-Kutta (default)
%              2 for fourth-order Runge-Kutta
%
%  Output:
%
%         y = output vector time history.
%         x = state vector time history.
%

%
%    Calls:
%      cvec.m
%      lsys_deq.m
%      ab3.m or ab3.mexw64
%      rk2.m or rk2.mexw64
%      rk4.m or rk4.mexw64
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Jun 1999 - Created and debugged, EAM.
%      27 Jul 1999 - Corrected error in output vector
%                    calculation, EAM.  
%      16 Jul 2002 - Vectorized two commands and corrected
%                    an error in the output vector calculation, EAM.
%      14 May 2004 - Added uopt, EAM.
%      03 Oct 2005 - Changed name to lsims.m, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
%      04 Jan 2010 - Added integrator selection option, EAM.
%      14 Jan 2010 - Changed model file name to lsys_deq.m for consistency, EAM.
%      26 Mar 2012 - Added ab3.m integrator option, EAM.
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
if nargin < 10 || isempty(iopt)
  iopt=1;
end
if nargin < 9 || isempty(uopt)
  uopt=1;
end
if nargin < 8 || isempty(c)
  c=0;
end
n=size(A,1);
if nargin < 7 || isempty(x0)
  x0=zeros(n,1);
end
x0=cvec(x0);
cl.c=c;
cl.A=A;
cl.B=B;
if iopt==0
  x=ab3('lsys_deq',u,t,x0,cl);
elseif iopt==1
  x=rk2('lsys_deq',u,t,x0,cl);
else
  x=rk4('lsys_deq',u,t,x0,cl);
end
y=(C*x' + D*u')';
return
