%
%  F16_CHK_CASES  Computes and verifies check cases for the F-16 aircraft.
%
%  Usage: f16_chk_cases;
%
%  Description:
%
%    Computes and verifies check cases for the F-16 nonlinear simulation.
%    The check cases are documented on pages 128 and 139 of the textbook:
%
%    Stevens, B.L. and Lewis, F.L.  "Aircraft Control and Simulation," 
%    John Wiley & Sons, Inc., New York, NY, 1992.  
%
%  Input:
%
%    None
%
%  Output:
%
%    Check case verification comparisons
%

%
%    Calls:
%      gen_f16_model.m
%      ac_deq.m
%      ac_trim.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      21 Feb 2013 - Created and debugged, EAM.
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
fprintf('\n\n F-16 Nonlinear Aircraft Simulation Check Cases ')
%
%  Load the data tables and trim the aircraft. 
%
gen_f16_model,
%
%  Check state derivatives at a selected flight condition
%  from page 128 of the Stevens and Lewis textbook.
%
xc=[500,-0.2,0.5,0.7,-0.8,0.9,-1,1,-1,1000,900,10000,90]';
uc=[0.9,20,-15,-20]';
cc=c;
cc.xcg=0.4;
xdc=[-75.23724,-0.4759990, -0.8813491, 12.62679, 0.9649671, 0.5809759,  ...
      2.505734, 0.3250820,   2.145926, 342.4439, -266.7707,  248.1241, -58.68999]'; 
%
%  State vector element mapping from Stevens and Lewis textbook
%  to F-16 nonlinear simulation, version 2.0.
%
indx=[1,3,2,7,8,9,4,5,6,10,11,12,13]';
%
%  Spot check the state derivative vector calculation.
%
xd=ac_deq(uc,xc,cc);
xdtol=0.03;
xdindx=find(abs(xdc-xd)>xdtol);
if isempty(xdindx)
  fprintf('\n\n State derivative check: PASS \n\n'),
else
  fprintf('\n\n State derivative check: FAIL '),
  fprintf('\n\n State derivative vector elements mismatched:')
  for i=1:length(xdindx),
    fprintf(' %i ',xdindx(i)),
  end
  fprintf('\n\n'),
end
fprintf('\n     Check     Computed     Difference \n'),
for i=1:length(xdc),
  fprintf('\n %10.4f  %10.4f   %10.4f',xdc(i),xd(i),xdc(i)-xd(i)),
end
fprintf('\n\n Press any key to continue ...'),pause,
%
%
%  Wings-level trim check case.
%
%
xt=[502,4.1e-09,0.03936,0,0,0,0,0.03936,pi/2,0,0,0,9.6447]';
ut=[0.1485,-1.931,-7.0e-08,8.3e-07]';
ct=c;
ct.xcg=0.3;
ct.xfree=[0,1,1,0,0,0,1,1,0,0,0,0]';
ct.xinit(12)=0;
%
%  Set up run parameters for the trim routine.
%
%  Use values defined in ct.xinit and ct.uinit
%  as the initial parameter values for trimming.
%
indx=find(ct.xfree==1);
if ~isempty(indx)
  p0=ct.xinit(indx);
end
indu=find(ct.ufree==1);
if ~isempty(indu)
  p0=[p0;ct.uinit(indu)];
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
[x0,u0,p,trm,lstop]=ac_trim(p0,ct,del,tol,ifd);
%
%  State trim check.
%
xtol=0.001;
xindx=find(abs(xt-x0)>xtol);
if isempty(xindx)
  fprintf('\n Wings-level trim state check: PASS \n\n'),
else
  fprintf('\n\n Wings-level trim state check: FAIL '),
  fprintf('\n\n State vector elements mismatched:')
  for i=1:length(xindx),
    fprintf(' %i ',xindx(i)),
  end
  fprintf('\n\n'),
end
fprintf('\n     Check     Computed     Difference \n'),
for i=1:length(xt),
  fprintf('\n %10.4f  %10.4f   %10.4f',xt(i),x0(i),xt(i)-x0(i)),
end
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Control trim check.
%
utol=0.001;
uindx=find(abs(ut-u0)>utol);
if isempty(uindx)
  fprintf('\n\n\n Wings-level trim control check: PASS \n\n'),
else
  fprintf('\n\n Wings-level trim control check: FAIL '),
  fprintf('\n\n Control vector elements mismatched:')
  for i=1:length(uindx),
    fprintf(' %i ',uindx(i)),
  end
  fprintf('\n\n'),
end
fprintf('\n     Check     Computed     Difference \n'),
for i=1:length(ut),
  fprintf('\n %10.4f  %10.4f   %10.4f',ut(i),u0(i),ut(i)-u0(i)),
end
fprintf('\n\n Press any key to continue ...'),pause,
%
%
%  Level turn trim check case.
%
%
xt=[502,4.8e-04,0.2485,-0.01555,0.2934,0.06071,1.367,0.05185,pi/2,0,0,0,67.4116]';
ut=[0.8499,-6.256,0.09891,-0.4218]';
ct=c;
ct.xcg=0.3;
ct.xfree=[0,0,1,1,1,1,1,1,0,0,0,0]';
ct.xinit(1)=502;
ct.xinit(2)=6.0e-04;
ct.xinit(3)=0.2;
ct.xinit(4)=0;
ct.xinit(5)=0.2;
ct.xinit(6)=0;
ct.xinit(7)=1;
ct.xinit(8)=0;
ct.xinit(12)=0;
ct.ufree=[1,1,1,1]';
ct.uinit=[0.8,-6,0.1,-0.2]';
ct.gam=0;
ct.trate=0.3*180/pi;
%
%  Set up run parameters for the trim routine.
%
%  Use values defined in c.xinit and c. uinit
%  as the initial parameter values for trimming.
%
indx=find(ct.xfree==1);
if ~isempty(indx)
  p0=ct.xinit(indx);
end
indu=find(ct.ufree==1);
if ~isempty(indu)
  p0=[p0;ct.uinit(indu)];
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
[x0,u0,p,trm,lstop]=ac_trim(p0,ct,del,tol,ifd);
%
%  State trim check.
%
xtol=0.001;
xindx=find(abs(xt-x0)>xtol);
if isempty(xindx)
  fprintf('\n Turn trim state check: PASS \n\n'),
else
  fprintf('\n\n Turn trim state check: FAIL '),
  fprintf('\n\n State vector elements mismatched:')
  for i=1:length(xindx),
    fprintf(' %i ',xindx(i)),
  end
  fprintf('\n\n'),
end
fprintf('\n     Check     Computed     Difference \n'),
for i=1:length(xt),
  fprintf('\n %10.4f  %10.4f   %10.4f',xt(i),x0(i),xt(i)-x0(i)),
end
fprintf('\n\n Press any key to continue ...'),pause,
%
%  Control trim check.
%
utol=0.02;
uindx=find(abs(ut-u0)>utol);
if isempty(uindx)
  fprintf('\n\n\n Turn trim control check: PASS \n\n'),
else
  fprintf('\n\n Turn trim control check: FAIL '),
  fprintf('\n\n Control vector elements mismatched:')
  for i=1:length(uindx),
    fprintf(' %i ',uindx(i)),
  end
  fprintf('\n\n'),
end
fprintf('\n     Check     Computed     Difference \n'),
for i=1:length(ut),
  fprintf('\n %10.4f  %10.4f   %10.4f',ut(i),u0(i),ut(i)-u0(i)),
end
fprintf('\n\n\n End of check cases \n\n'),
return
