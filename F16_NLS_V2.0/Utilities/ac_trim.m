function [x0,u0,p,trm,lstop] = ac_trim(p0,c,del,tol,ifd)
%
%  AC_TRIM  Computes a trim solution for the nonlinear equations of motion.  
%
%  Usage:  [x0,u0,p,trm,lstop] = ac_trim(p0,c,del,tol,ifd);
%
%  Description:
%
%    Computes the trim solution and the nonlinear state equation
%    derivatives, along with ROC and level turn constraints.  
%
%  Inputs:
%
%      p0 = initial parameter vector with elements comprised of the missing
%           information from the state and control vectors.
%
%       State vector elements are:
%         x(1)  = airspeed, vt  (ft/s) 
%         x(2)  = sideslip angle, beta  (rad)
%         x(3)  = angle of attack, alpha  (rad) 
%         x(4)  = roll rate, p (rad/s)
%         x(5)  = pitch rate, q (rad/s)
%         x(6)  = yaw rate, r  (rad/s)
%         x(7)  = roll angle, phi  (rad)
%         x(8)  = pitch angle, the  (rad)
%         x(9)  = yaw angle, psi  (rad)
%         x(10) = xe  (ft)
%         x(11) = ye  (ft)
%         x(12) = h   (ft) 
%         x(13) = pow (percent, 0 <= pow <= 100)
%
%       Control vector elements are:
%         u(1) = throttle input, thtl  (fraction of full power, 0 <= thtl <= 1.0)
%         u(2) = stabilator input, stab  (deg)
%         u(3) = aileron input, ail  (deg)
%         u(4) = rudder input, rdr  (deg)
%                and so on if there are more controls
%
%       c = c.c(1) through c.c(9) = inertia constants.
%           c.mass  = aircraft mass, slugs.
%           c.xcg   = longitudinal CG location,
%                     distance normalized by the MAC.
%           c.xcgr  = reference longitudinal CG location,
%                     distance normalized by the MAC.
%           c.heng  = angular momentum for rotating mass
%                     of the propulsion system.
%           c.sarea = wing reference area, ft2.
%           c.bspan = wing span, ft.
%           c.cbar  = wing MAC, ft.
%           c.lim   = array of hard limits for the controls.
%           c.ac    = name of the aircraft.
%           c.xfree = vector indicating free states for trim:
%                     = 1 for free state
%                     = 0 for fixed state
%           c.xinit = initial state vector for trim, 
%                     including fixed state values.
%           c.ufree = vector indicating free controls for trim:
%                     = 1 for free control
%                     = 0 for fixed control
%           c.uinit = initial control vector for trim, 
%                     including fixed control values.
%           c.gam   = flight path angle at trim, deg.
%           c.trate = turn rate at trim, deg/s.
%     del = vector of parameter perturbations in fraction of nominal value.
%     tol = distance in parameter space that defines convergence.
%     ifd = finite difference method flag:
%           = 1 for central differences
%           = 0 for forward differences
%
%  Outputs:
%
%      x0 = trimmed state vector.
%      u0 = trimmed control vector.
%       p = parameter vector with elements comprised of the missing
%           information from the state and control vectors.
%     trm = vector of trim equation values:
%             trm(1)  = xd(1)
%             trm(2)  = xd(2)
%             trm(3)  = xd(3)
%             trm(4)  = xd(4)
%             trm(5)  = xd(5)
%             trm(6)  = xd(6)
%             trm(7)  = xd(7)
%             trm(8)  = xd(8)
%             trm(9)  = xd(10) turn constraint solved for zero
%             trm(10) = ROC contraint solved for zero
%    lstop = convergence flag:
%            = 1 for converged solution.
%            = 0 for exit on maximum iteration count.
%

%
%    Calls:
%      trim_eqs.m
%      solves.m
%      ic_ftrm.m
%      euler_limits.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Nov 2006 - Created and debugged, EAM.
%      26 Dec 2006 - Added call to ic_ftrm.m, added x0 and u0 outputs, EAM.
%      26 Dec 2006 - Added lstop output, EAM.
%      03 Dec 2007 - Changed name of solve.m to solves.m, EAM.
%      05 Sep 2008 - Added Euler angle limiting on x0, EAM.
%      21 Feb 2013 - Modified for upgraded turn constraint equations, EAM. 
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
%  Check input parameter vector length against
%  the trim option selections.  
%
if (sum(c.xfree)+sum(c.ufree))~=length(p0)
  error('Parameter length mismatch in ac_trm.m')
end
%
%  Check for too many free parameters - there are eight trim equations.  
%
if (sum(c.xfree)+sum(c.ufree)) > 10
  error('Too many free parameters in ac_trm.m')
end
%
%  Find values of the free parameters for the trim solution.  
%
[p,lstop]=solves('trim_eqs',p0,c,del,tol,ifd);
%
%  Compute the trim quantities.
%
trm=trim_eqs(p,c);
%
%  Use the trim results to assemble the initial state and control vectors.
%
[x0,u0]=ic_ftrm(p,c.xfree,c.xinit,c.ufree,c.uinit,c.ac);
%
%  Euler angle limits.
%
[x0(7),x0(8),x0(9)]=euler_limit(x0(7),x0(8),x0(9));
return
