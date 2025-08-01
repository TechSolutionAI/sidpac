%
%  GEN_F16_MODEL  Trims the F-16 nonlinear simulation and generates linear models using finite differences.
%
%  Usage: gen_f16_model;
%
%  Description:
%
%    This program trims the F-16 nonlinear simulation, 
%    then computes the linear system matrices 
%    using central finite differences.  
%
%  Input:
%
%    None
%
%  Output:
%
%    A,B,C,D = linear system matrices.
%         x0 = trim state vector.
%         u0 = trim control vector.
%          c = c.c(1) through c.c(9) = inertia constants.
%              c.c vector elements are:
%              c.mass    = aircraft mass, slugs.
%              c.xcg     = longitudinal CG location,
%                          distance normalized by the MAC.
%              c.xcgr    = reference longitudinal CG location,
%                          distance normalized by the MAC.
%              c.heng    = angular momentum for rotating mass
%                          of the propulsion system.
%              c.sarea   = wing reference area, ft2.
%              c.bspan   = wing span, ft.
%              c.cbar    = wing MAC, ft.
%              c.lim     = array of hard limits for the controls.
%              c.ac      = name of the aircraft.
%              c.xfree   = vector indicating free states for trim:
%                          = 1 for free state
%                          = 0 for fixed state
%              c.xinit   = initial state vector for trim, 
%                          including fixed state values.
%              c.ufree   = vector indicating free controls for trim:
%                          = 1 for free control
%                          = 0 for fixed control
%              c.uinit   = initial control vector for trim, 
%                          including fixed control values.
%              c.gam     = flight path angle at trim, deg.
%              c.gamfree = flag indicating free gamma for trim:
%                          = 1 for free gamma
%                          = 0 for fixed gamma = c.gam
%              c.trate   = turn rate at trim, deg/s.
%              c.x0      = initial state vector.
%              c.u0      = initial control vector.
%        trm = vector of trim equation values:
%              trm(1)  = xd(1)
%              trm(2)  = xd(2)
%              trm(3)  = xd(3)
%              trm(4)  = xd(4)
%              trm(5)  = xd(5)
%              trm(6)  = xd(6)
%              trm(7)  = xd(7)
%              trm(8)  = xd(8)
%              trm(9)  = xd(10) turn constraint solved for zero.
%              trm(10) = ROC contraint solved for zero.
%

%
%    Calls:
%      f16_setup.m
%      f16_props.m
%      ac_trim.m
%      ac_deq.m
%      lnze.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Apr 1995 - Created and debugged, EAM.
%      06 Oct 2000 - Modified to avoid setting vt and alt in the workspace, EAM.
%      24 Nov 2006 - Modified to use generic code, EAM.
%      09 Jun 2017 - Added c.gamfree, EAM.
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
d2r=pi/180;
if exist('c','var')==0
  c=f16_props;
end
f16_setup;
%
%  Trim option settings.
%
%  Ones make the corresponding state or control
%  free in the trimming procedure.  
%
%    x = [ vt, beta,  alpha,  p,  q,  r, phi,   the,  psi, xe, ye,     h ]'
%
c.xfree=[   1,    1,      0,  0,  0,  0,   1,     1,    0,  0,  0,     0 ]';
c.xinit=[ 502,    0,  5*d2r,  0,  0,  0,   0, 5*d2r, pi/2,  0,  0, 10000 ]';
%
%  u = [thtl, stab, ail, rdr]'
%
c.ufree=[  1,    1,   1,   1]';
c.uinit=[  0,   -6,   0,   0]';
%
%  Flight path angle, deg.
%
c.gam=0;
%
%  Allow flight path angle to be chosen freely (without constraint)
%  if c.gamfree exists and c.gamfree=1.  This is useful for trim in gliding flight. 
%
c.gamfree=0;
%
%  Turn rate, deg/s.
%
c.trate=0;
%
%  Set up run parameters for the trim routine.
%
%  Use values defined in c.xinit and c.uinit
%  as the initial parameter values for trimming.
%
indx=find(c.xfree==1);
if ~isempty(indx)
  p0=c.xinit(indx);
end
indu=find(c.ufree==1);
if ~isempty(indu)
  p0=[p0;c.uinit(indu)];
end
np=length(p0);
del=0.01*ones(np,1);
if exist('tol','var')==0
  tol=1.0e-08;
end
if exist('ifd','var')==0
  ifd=1;
end
%
%  Find the trim solution.  
%
[x0,u0,p,trm,lstop]=ac_trim(p0,c,del,tol,ifd);
%
%  Store the trim solution in data structure c 
%  as the initial conditions.
%
c.x0=x0;
c.u0=u0;
%
%  Display the trim solution.
%
if lstop==1
  fprintf('\n');
  fprintf(' Trim solution: \n\n'),
  fprintf('    pow = %8.2f percent     thtl = %7.2f \n\n', x0(13), u0(1));
  fprintf('     vt = %8.2f ft/s        stab = %7.2f deg\n', x0(1), u0(2));
  fprintf('  alpha = %8.2f deg          ail = %7.2f deg\n', x0(3)/d2r, u0(3));
  fprintf('   beta = %8.2f deg          rdr = %7.2f deg\n\n', x0(2)/d2r, u0(4));
  fprintf('    phi = %8.2f deg            p = %7.2f deg/s\n', x0(7)/d2r, x0(4)/d2r);
  fprintf('    the = %8.2f deg            q = %7.2f deg/s\n', x0(8)/d2r, x0(5)/d2r);
  fprintf('    psi = %8.2f deg            r = %7.2f deg/s\n\n', x0(9)/d2r, x0(6)/d2r);
  fprintf('     xn = %8.2f ft\n', x0(10));
  fprintf('     xe = %8.2f ft\n', x0(11));
  fprintf('    alt = %8.2f ft\n\n', x0(12));
end
%
%  Longitudinal case.
%
if exist('lonflg','var')==0
  lonflg=1;
end
if lonflg==1
  if exist('iu','var')==0
    iu=[1,2]'; 
  end
  if exist('ix','var')==0
    ix=[1,3,5,8,13]';
  end
else
%
%  Lateral case.
%
  if exist('iu','var')==0
    iu=[3,4]';
  end
  if exist('ix','var')==0
    ix=[2,4,6,7]';
  end
end
[A,B,C,D]=lnze('ac_deq',u0,x0,c,iu,ix,del);
return
