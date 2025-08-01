function [A,B,C,D,p,ev,sys] = ssest(fdata,ldyn,lplot)
%
%  SSEST  Identifies linear state-space dynamics using equation-error parameter estimation.
%
%  Usage: [A,B,C,D,p,ev,sys] = ssest(fdata,ldyn,lplot);
%
%  Description:
%
%    Identifies a linearized state-space dynamic model
%    based on fdata, using equation-error parameter estimation.  
%    Identified linear dynamics are output as sys=[A,B;C,D].  
%    Corresponding eigenvalues are output in ev.  
%
%  Input:
%
%      fdata = flight data array cut according to user input.
%       ldyn = linearized dynamics flag (optional):
%              = 1 for longitudinal (default)
%              = 2 for lateral
%      lplot = plot flag (optional):
%              = 0 to skip the plot (default)
%              = 1 for plot
%
%  Output:
%
%    A,B,C,D = state-space system matrices.
%          p = vector of equation-error parameter estimates. 
%         ev = eigenvalues of A.
%        sys = identified linear dynamics = [A,B;C,D].
%

%
%    Calls:
%      compcss.m
%      compfmc.m
%      lesq.m
%      damps.m
%      sid_plot_setup.m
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
d2r=pi/180;
npts=size(fdata,1);
if nargin < 3 || isempty(lplot)
  lplot=0;
end
if nargin < 2 || isempty(ldyn)
  ldyn=1;
end
c=compcss(fdata);
%
fdata=compfmc(fdata);
if ldyn==1
%
%  Longitudinal dynamics
%
  ns=4;
  nc=3;
  no=6;
  p0=zeros(ns*(ns+nc)+no,1);
  np=length(p0);
%
%  ip element = 1 to estimate the corresponding parameter.
%             = 0 to exclude the corresponding parameter from the estimation.
%
%      V  alpha   q  the  de  df  bias
  ip=[ 0,     0,  0,   0,  0,  0,    0,...
       0,     1,  1,   0,  1,  0,    1,...
       0,     1,  1,   0,  1   0,    1,...
       0,     0,  0,   0,  0,  0,    0,...
       0,     0,  0,   0,  0,  1]';
%      V  alpha   q  the  ax  az
  indx=find(ip==1);
%
%  Use equation-error parameter estimates.  
%
  [yZ,pZ,crbZ,s2Z] = lesq([fdata(:,4)*d2r,fdata(:,72),fdata(:,14)*d2r,ones(npts,1)],fdata(:,63));
  [ym,pm,crbm,s2m] = lesq([fdata(:,4)*d2r,fdata(:,72),fdata(:,14)*d2r,ones(npts,1)],fdata(:,65));
  p0(indx(1:4))=pZ;
  p0(indx(5:8))=pm;
  p=[pZ;pm];
%
%  Set known kinematic terms in the A matrix.
%
  g=c.vo/c.vog;
  p0(4)=-g;
  p0(24)=1;
%
%  Assemble the system matrices.
%
  S=[p0(1:ns+nc)';...
     p0(ns+nc+1:2*(ns+nc))';...
     p0(2*(ns+nc)+1:3*(ns+nc))';...
     p0(3*(ns+nc)+1:4*(ns+nc))'];
  A=S(:,[1:ns]);
  B=S(:,[ns+1:ns+nc]);
  C=zeros(no,ns);
  C([1:ns],[1:ns])=eye(ns,ns);
  D=zeros(no,nc);
  D(:,nc)=p0(ns*(ns+nc)+1:np);
%
%  Multiply the parameters by 
%  dimensionalizing constants.  
%
  k1=c.qs/c.mass;
  k2=c.qs/(c.mass*c.vo);
  k3=c.qsc*c.ci(7);
%
  A(1,1)=A(1,1)*k1/c.vo;
%
%  The kinematic term must be added 
%  for the non-dimensional model.  
%
  A(1,2)=A(1,2)*k1 + g;
  A(1,3)=A(1,3)*k1*c.c2v;
  B(1,[1:3])=B(1,[1:3])*k1;
%
  A(2,1)=A(2,1)*k2/c.vo;
  A(2,2)=A(2,2)*k2;
%
  A(2,3)=A(2,3)*k2*c.c2v + 1;
  B(2,[1:3])=B(2,[1:3])*k2;
%
  A(3,1)=A(3,1)*k3/c.vo;
  A(3,2)=A(3,2)*k3;
  A(3,3)=A(3,3)*k3*c.c2v;
  B(3,[1:3])=B(3,[1:3])*k3;
%
%  Accelerometer outputs depend on parameters in the state equations.
%
%  ax
%
  C(5,1)=A(1,1)/g;
  C(5,2)=(A(1,2)-g)/g;
  C(5,3)=A(1,3)/g;
  D(5,[1:2])=B(1,[1:2])/g;
%
%  az
%
  C(6,[1:2])=A(2,[1:2])*c.vog;
  C(6,3)=(A(2,3)-1)*c.vog;
  D(6,[1:2])=B(2,[1:2])*c.vog;
%
%  Short period approximation.
%
  A=A([2:3],[2:3]);
  B=B([2:3],1);
  C=C([2,3,6],[2:3]);
  D=D([2,3,6],1);
else
%
%  Lateral dynamics
%
  ns=4;
  nc=3;
  no=5;
  p0=zeros(ns*(ns+nc)+no,1);
  np=length(p0);
%
%  ip element = 1 to estimate the corresponding parameter.
%             = 0 to exclude the corresponding parameter from the estimation.
%
%      beta   p   r  phi  da  dr  bias
  ip=[    1,  1,  1,   0,  1,  1,    1,...
          1,  1,  1,   0,  1,  1,    1,...
          1,  1,  1,   0,  1,  1,    1,...
          0,  0,  0,   0,  0,  0,    1,...
          0,  0,  0,   0,  1]';
%      beta   p   r  phi  ay
  indx=find(ip==1);
%
%  Use equation-error parameter estimates.  
%
  [yY,pY,crbY,s2Y] = lesq([fdata(:,3)*d2r,fdata(:,[71,73]),fdata(:,[15,16])*d2r,ones(npts,1)],fdata(:,62));
  [y1,p1,crb1,s21] = lesq([fdata(:,3)*d2r,fdata(:,[71,73]),fdata(:,[15,16])*d2r,ones(npts,1)],fdata(:,64));
  [yn,pn,crbn,s2n] = lesq([fdata(:,3)*d2r,fdata(:,[71,73]),fdata(:,[15,16])*d2r,ones(npts,1)],fdata(:,66));
  p0(indx(1:6))=pY;
  p0(indx(7:12))=p1;
  p0(indx(13:18))=pn;
  p=[pY;p1;pn];
%
%  Set the known kinematic terms in the A matrix.
%
  p0(4)=c.dgdp;
  p0(23)=1;
  p0(24)=c.tt;
%
%  Assemble the system matrices.
%
  S=[p0(1:ns+nc)';...
     p0(ns+nc+1:2*(ns+nc))';...
     p0(2*(ns+nc)+1:3*(ns+nc))';...
     p0(3*(ns+nc)+1:4*(ns+nc))'];
  A=S(:,[1:ns]);
  B=S(:,[ns+1:ns+nc]);
  C=zeros(no,ns);
  C([1:ns],[1:ns])=eye(ns,ns);
  D=zeros(no,nc);
  D(:,nc)=p0(ns*(ns+nc)+1:np);
%
%  Multiply the parameters by 
%  dimensionalizing constants.  
%
  k1=c.qs/(c.mass*c.vo);
%
  A(1,1)=A(1,1)*k1;
%
%  The kinematic term must be added 
%  for the non-dimensional model.  
%  In the dimensional case, the kinematic 
%  terms are lumped together with Yp and Yr.  
%
  A(1,2)=A(1,2)*k1*c.b2v + c.sa;
  A(1,3)=A(1,3)*k1*c.b2v - c.ca;
  B(1,[1:3])=B(1,[1:3])*k1;
%
  A(2,1)=A(2,1)*c.qsb;
  A(2,2)=A(2,2)*c.qsb*c.b2v;
  A(2,3)=A(2,3)*c.qsb*c.b2v;
  B(2,[1:3])=B(2,[1:3])*c.qsb;
%
  A(3,1)=A(3,1)*c.qsb;
  A(3,2)=A(3,2)*c.qsb*c.b2v;
  A(3,3)=A(3,3)*c.qsb*c.b2v;
  B(3,[1:3])=B(3,[1:3])*c.qsb;
%
%  Isolate state derivatives for p and r 
%  on the left-hand side.  
%
  Ao=A;
  A(2,:)=c.ci(3)*Ao(2,:)+c.ci(4)*Ao(3,:);
  A(3,:)=c.ci(4)*Ao(2,:)+c.ci(9)*Ao(3,:);
  Bo=B;
  B(2,:)=c.ci(3)*Bo(2,:)+c.ci(4)*Bo(3,:);
  B(3,:)=c.ci(4)*Bo(2,:)+c.ci(9)*Bo(3,:);
%
%  Accelerometer outputs depend on parameters in the state equations.
%
%  ay
%
  C(5,1)=A(1,1)*c.vog;
  C(5,2)=(A(1,2)-c.sa)*c.vog;
  C(5,3)=(A(1,3)+c.ca)*c.vog;
  D(5,[1:2])=B(1,[1:2])*c.vog;
end
%
%  Identified linear model.
%
ev=eig(A);
sys=[A,B;C,D];
damps(A);
if lplot==1
  sid_plot_setup;
  plot(real(ev),imag(ev),'xr','LineWidth',2,'MarkerSize',10),
  grid on,
  axis([floor(min(real(ev)))-5 ceil(max(real(ev)))+1 floor(min(imag(ev)))-2 ceil(max(imag(ev)))+2]),
  title('Eigenvalues in the Complex Plane','FontSize',10,'FontAngle','Italic','FontWeight','bold'),
  xlabel('Real'),ylabel('Imag'),
end
return
