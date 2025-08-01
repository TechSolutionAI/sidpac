function [A,B] = lnze_aero(u,x,c,iu,ix,pert)
%
%  LNZE_AERO  Generates local linear aerodynamic models using finite differences.  
%
%  Usage: [A,B] = lnze_aero(u,x,c,iu,ix,pert);
%
%  Description:
%
%    Computes linear aerodynamic influence coefficients 
%    (stability and control derivatives) from a general 
%    aerodynamic model, using central finite differences.  
%
%  Input:
%
%      u = nominal control vector = [ thtl (0 <= thtl <= 1.0)
%                                     el   (deg)
%                                     ail  (deg)
%                                     rdr  (deg) ];  (possibly additional controls)
%
%      x = nominal state vector = [   vt (ft/s)
%                                   beta (rad)
%                                  alpha (rad)
%                                   prad (rad/s)
%                                   qrad (rad/s)
%                                   rrad (rad/s)
%                                    phi (rad)
%                                    the (rad)
%                                    psi (rad)
%                                    xe  (ft)
%                                    ye  (ft)
%                                     h  (ft)  
%                                    pow (percent, 0 <= pow <= 100) ];
%
%      c = c.c(1) through c.c(9) = inertia constants.
%          c.c vector elements are:
%            c(1) = ((iyy-izz)*izz - ixz^2)/gam    ;    gam=ixx*izz-ixz^2
%            c(2) = (ixx-iyy+izz)*ixz/gam
%            c(3) = izz/gam
%            c(4) = ixz/gam
%            c(5) = (izz-ixx)/iyy
%            c(6) = ixz/iyy
%            c(7) = 1.0/iyy
%            c(8) = (ixx*(ixx-iyy) + ixz^2)/gam
%            c(9) = ixx/gam
%          c.mass  = aircraft mass, slugs.
%          c.xcg   = longitudinal CG location,
%                    distance normalized by the MAC.
%          c.xcgr  = reference longitudinal CG location,
%                    distance normalized by the MAC.
%          c.heng  = angular momentum for rotating mass
%                    of the propulsion system.
%          c.sarea = wing reference area, ft2.
%          c.bspan = wing span, ft.
%          c.cbar  = wing MAC, ft.
%          c.lim   = array of hard limits for the controls.
%          c.ac    = name of the aircraft.
%     iu = index vector indicating which controls are to be included
%          and in what order.
%     ix = index vector indicating which states are to be included
%          and in what order.
%   pert = scalar or vector for state and control perturbations.
%
%  Output:
%
%      A = state influence coefficient matrix, rows = [CX,CZ,Cm,CY,C1,Cn]'.
%      B = control influence coefficient matrix, rows = [CX,CZ,Cm,CY,C1,Cn]'.
%

%
%    Calls:
%      cvec.m
%       atm.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      30 May 2008 - Created and debugged, EAM.
%      27 Oct 2009 - Added individual perturbation sizes, EAM.
%      11 Sep 2011 - Repaired CXq and vt reset errors, EAM.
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
%  Determine the selected number of states and controls
%  for the influence calculation.
%
ix=cvec(ix);
ix=ix(find(ix~=0));
ns=length(ix);
%
iu=cvec(iu);
iu=iu(find(iu~=0));
ni=length(iu);
%
%  Perturbation sizes.
%
pert=cvec(pert);
if length(pert)~=(ns+ni)
  pert=pert(1)*ones(ns+ni,1);
end
%
%  Constants.
%
r2d=180/pi;
%
%  Linearization loop.
%
nac=6;
A=zeros(nac,ns);B=zeros(nac,ni);
xo=x;uo=u;
%
%  First the A matrix.
%
for j=1:ns,
  k=ix(j);
  dx=pert(j);
%   if pert(j)>abs(xo(k)),
%     dx=pert(j);
%   else
%     dx=pert(j)*xo(k);
%   end
%
%  Positive perturbation.
%
  x(k)=xo(k)+dx;
%
%  Assign state and control variables.
%
  vt=x(1);
  betad=x(2)*r2d;
  alphad=x(3)*r2d;
  prad=x(4);
  qrad=x(5);
  rrad=x(6);
  alt=x(12);
%
%  Compute air data.
%
  [mach,qbar]=atm(vt,alt);
%
%  Compute aerodynamic force and moment coefficients.
%
  [CXp,CYp,CZp,C1p,Cmp,Cnp]=eval([c.ac,'_aero(vt,alphad,betad,prad,qrad,rrad,mach,u,c);']);
%
%  Negative perturbation.
%
  x(k)=xo(k)-dx;
%
%  Assign state and control variables.
%
  vt=x(1);
  betad=x(2)*r2d;
  alphad=x(3)*r2d;
  prad=x(4);
  qrad=x(5);
  rrad=x(6);
  alt=x(12);
%
%  Compute air data.
%
  [mach,qbar]=atm(vt,alt);
%
%  Compute aerodynamic force and moment coefficients.
%
  [CXm,CYm,CZm,C1m,Cmm,Cnm]=eval([c.ac,'_aero(vt,alphad,betad,prad,qrad,rrad,mach,u,c);']);
%
%  Restore perturbed state.
%
  x(k)=xo(k);
  vt=x(1);
%
%  Compute influence coefficients, 1/rad (alpha and beta derivatives),
%  or dimensionless (non-dimensional angular rate derivatives).  
%
  if k==5
    c2v=c.cbar/(2*vt);
    A(1,j)=(CXp-CXm)/(2*dx*c2v);
    A(2,j)=(CZp-CZm)/(2*dx*c2v);
    A(3,j)=(Cmp-Cmm)/(2*dx*c2v);
  else
    A(1,j)=(CXp-CXm)/(2*dx);
    A(2,j)=(CZp-CZm)/(2*dx);
    A(3,j)=(Cmp-Cmm)/(2*dx);
  end
  if k==4 || k==6
    b2v=c.bspan/(2*vt);
    A(4,j)=(CYp-CYm)/(2*dx*b2v);
    A(5,j)=(C1p-C1m)/(2*dx*b2v);
    A(6,j)=(Cnp-Cnm)/(2*dx*b2v);
  else
    A(4,j)=(CYp-CYm)/(2*dx);
    A(5,j)=(C1p-C1m)/(2*dx);
    A(6,j)=(Cnp-Cnm)/(2*dx);
  end
end
%
%  Now the B matrix.
%
%
%  Assign state variables.
%
vt=x(1);
betad=x(2)*r2d;
alphad=x(3)*r2d;
prad=x(4);
qrad=x(5);
rrad=x(6);
alt=x(12);
%
%  Compute air data.
%
[mach,qbar]=atm(vt,alt);
for j=1:ni,
  k=iu(j);
  du=pert(ns+j);
%   if pert(ns+j)>abs(uo(k)),
%     du=pert(ns+j);
%   else
%     du=pert(ns+j)*uo(k);
%   end
%
%  Positive perturbation.
%
  u(k)=uo(k)+du;
%
%  Compute aerodynamic force and moment coefficients.
%
  [CXp,CYp,CZp,C1p,Cmp,Cnp]=eval([c.ac,'_aero(vt,alphad,betad,prad,qrad,rrad,mach,u,c);']);
%
%  Negative perturbation.
%
  u(k)=uo(k)-du;
%
%  Compute aerodynamic force and moment coefficients.
%
  [CXm,CYm,CZm,C1m,Cmm,Cnm]=eval([c.ac,'_aero(vt,alphad,betad,prad,qrad,rrad,mach,u,c);']);
%
%  Restore perturbed control.
%
  u(k)=uo(k);
%
%  Compute influence coefficients, 1/rad.  
%
  B(1,j)=r2d*(CXp-CXm)/(2*du);
  B(2,j)=r2d*(CZp-CZm)/(2*du);
  B(3,j)=r2d*(Cmp-Cmm)/(2*du);
  B(4,j)=r2d*(CYp-CYm)/(2*du);
  B(5,j)=r2d*(C1p-C1m)/(2*du);
  B(6,j)=r2d*(Cnp-Cnm)/(2*du);
end  
return
