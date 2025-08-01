function [sys,syss,ev,evs] = cmpdyn(fdata,c,ldyn)
%
%  CMPDYN  Compares identified linear dynamics to linearized simulation.
%
%  Usage: [sys,syss,ev,evs] = cmpdyn(fdata,c,ldyn);
%
%  Description:
%
%    Compares linear dynamics identifed from fdata
%    to linearized dynamics from a nonlinear aircraft simulation. 
%    The nonlinear aircraft simulation is specified in c.ac.  
%    Identified linear dynamics are output as sys=[A,B;C,D], 
%    and linearized dynamics from central finite differences
%    are output as syss=[As,Bs;Cs,Ds].  Corresponding eigenvalues
%    are output in ev and evs, respectively.  Draws a plot
%    comparing identified eigenvalues with eigenvalues 
%    from the linearized simulation.  
%
%  Input:
%
%    fdata = flight data array cut according to user input.
%        c = vector or data structure of constants.
%     ldyn = linearized dynamics flag (optional):
%            = 1 for longitudinal (default)
%            = 2 for lateral
%
%  Output:
%
%      sys = identified linear dynamics = [A,B;C,D].
%     syss = linear dynamics from linearizing the simulation = [As,Bs;Cs,Ds].
%       ev = eigenvalues of A.
%      evs = eigenvalues of As.
%
%    graphics:
%      eigenvalue comparison plot
%

%
%    Calls:
%      compfmc.m
%      ssest.m
%      lnze.m
%      damps.m
%      sid_plot_setup.m
%      gen_c.ac_model.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     15 Nov 2011 - Created and debugged, EAM.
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
if nargin < 3 || isempty(ldyn)
  ldyn=1;
end
g=32.174;
%
%  Linearized simulation state-space model.
%
if ldyn==1
  ix=[3,5]';
  iu=2;
  eval(['gen_',c.ac,'_model']);
  C(3,1)=A(1,1)*x0(1)/g;
  C(3,2)=(A(1,2)-1)*x0(1)/g;
  D(3,1)=B(1,1)*x0(1)/g;
else
  ix=[2,4,6,7]';
  iu=[3,4]';
  eval(['gen_',c.ac,'_model']);
  C(5,1)=A(1,1)*x0(1)/g;
  C(5,2)=(A(1,2)-sin(x0(3)))*x0(1)/g;
  C(5,3)=(A(1,3)+cos(x0(3)))*x0(1)/g;
  D(5,[1:2])=B(1,[1:2])*x0(1)/g;
end
As=A;Bs=B;Cs=C;Ds=D;
syss=[As,Bs;Cs,Ds];
fprintf('\n\n Linearized simulation: '),
damps(As);
evs=eig(As);
sid_plot_setup;
plot(real(evs),imag(evs),'xr','LineWidth',2,'MarkerSize',10),
axis([floor(min(real(evs)))-5 ceil(max(real(evs)))+1 floor(min(imag(evs)))-2 ceil(max(imag(evs)))+2]),
grid on,hold on,
%
%  Identified linear state-space model.
%
fdata=compfmc(fdata);
fprintf('\n\n Identified: '),
[A,B,C,D,p,ev,sys] = ssest(fdata,ldyn,0);
plot(real(ev),imag(ev),'db','LineWidth',2,'MarkerSize',6),
legend('simulation database','flight data'),
title('Eigenvalues in the Complex Plane','FontSize',10,'FontAngle','Italic','FontWeight','bold'),
xlabel('Real'),ylabel('Imag'),
hold off,
return
