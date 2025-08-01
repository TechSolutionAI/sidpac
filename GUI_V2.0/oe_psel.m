function coe = oe_psel(fdata,runopt,dopt,p0,ip,ims,imo,x0,u0,plab)
%
%  OE_PSEL  Implements settings for output-error parameter estimation.  
%
%  Usage: coe = oe_psel(fdata,runopt,dopt,p0,ip,ims,imo,x0,u0,plab);
%
%  Description:
%
%    Initializes and selects the states, outputs,
%    and dynamic model parameters to be estimated  
%    for output-error parameter estimation. 
%
%  Input:
%    
%   fdata = flight data array in standard configuration.
%  runopt = dynamic model flag (optional):
%           = 1 for longitudinal dynamics (default)
%           = 2 for lateral dynamics
%   dopt  = dimensional parameters flag:
%           = 1 for nondimensional parameters (default) 
%           = 2 for dimensional parameters
%      p0 = initial values for the estimated 
%           parameter vector poe (optional).  
%      ip = index vector indicating which parameters 
%           are to be estimated (optional).  
%     ims = index vector indicating which states 
%           will use measured values (optional).
%     imo = index vector indicating which model outputs
%           will be calculated (optional).
%      x0 = initial state vector.
%      u0 = initial control vector.
%    plab = labels for the model parameters.
%
%  Output:
%
%    coe = cell structure:
%          coe.p0     = vector of initial parameter values.
%          coe.ip     = index vector to select estimated parameters.
%          coe.ims    = index vector to select measured states.
%          coe.imo    = index vector to select model outputs.
%          coe.x0     = initial state vector.
%          coe.u0     = initial control vector.
%          coe.fdata  = standard array of measured flight data, 
%                       geometry, and mass/inertia properties.  
%          coe.plab   = labels for the parameters.
%          coe.runopt = dynamic model flag:
%                       = 1 for longitudinal dynamics
%                       = 2 for lateral dynamics
%          coe.dopt   = dimensional parameters flag:
%                       = 1 for nondimensional parameters 
%                       = 2 for dimensional parameters
%

%
%    Calls:
%      massprop.m
%      lesq.m
%      deriv.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      06 Aug 2006 - Created and debugged, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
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
%  Constants.  
%
npts=size(fdata,1);
dt=fdata(2,1)-fdata(1,1);
d2r=pi/180;
g=32.174;
coe.vo=mean(fdata(:,2));
coe.vog=coe.vo/g;
coe.qbar=mean(fdata(:,27));
coe.qs=coe.qbar*fdata(1,77);
coe.qsc=coe.qs*fdata(1,79);
coe.c2v=fdata(1,79)/(2*coe.vo);
coe.qsb=coe.qs*fdata(1,78);
coe.b2v=fdata(1,78)/(2*coe.vo);
coe.sa=sin(mean(fdata(:,4)*d2r));
coe.ca=cos(mean(fdata(:,4)*d2r));
coe.dgdp=g*cos(mean(fdata(:,9)*d2r))/coe.vo;
coe.tt=tan(mean(fdata(:,9)*d2r));
coe.ct=cos(mean(fdata(:,9)*d2r));
[ci,mass] = massprop(fdata);
coe.ci=ci;
coe.mass=mass;
%
%  Default values are longitudinal nondimensional derivatives.
%
%  runopt = 1 for longitudinal dynamics
%         = 2 for lateral dynamics
%
if nargin < 2 || isempty(runopt)
  runopt=1;
end
%
%  dopt = 1 for nondimensional parameters
%       = 2 for dimensional parameters
%
if nargin < 3 || isempty(runopt)
  dopt=1;
end
%
%  Parameters to be estimated.
%
if nargin < 4 || isempty(p0) || nargin < 5 || isempty(ip)
  if runopt==1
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
    ip=zeros(np,1);
%          V  alpha  q  the  de  df  bias
    indx=[      9,  10,      12,      14,...
               16,  17,      19,      21,...
                                      28,...
                                 34]';
%          V  alpha  q  the  ax  az
    ip(indx)=ones(length(indx),1);
%
%  Use equation-error parameter estimates for initial values.  
%
    if dopt==1
      [yZ,pZ,crbZ,s2Z] = lesq([fdata(:,4)*d2r,fdata(:,72),fdata(:,14)*d2r,ones(npts,1)],fdata(:,63));
      [ym,pm,crbm,s2m] = lesq([fdata(:,4)*d2r,fdata(:,72),fdata(:,14)*d2r,ones(npts,1)],fdata(:,65));
      p0(9)=pZ(1);
      p0(10)=pZ(2);
      p0(12)=pZ(3);
      p0(14)=pZ(4);
      p0(16:17)=pm(1:2);
      p0(19)=pm(3);
      p0(21)=pm(4);
    else
      [yZ,pZ,crbZ,s2Z] = lesq([fdata(:,[4,6,14])*d2r,ones(npts,1)],fdata(:,13));
      qd=deriv(fdata(:,6)*d2r,dt);
      [ym,pm,crbm,s2m] = lesq([fdata(:,[4,6,14])*d2r,ones(npts,1)],qd);
%
%  Include the kinematic terms in  
%  the Xa and Zq parameters, for better identifiability.  
%
      p0(2)=g;
      p0(9)=pZ(1)/coe.vog;
      p0(10)=pZ(2)/coe.vog + 1;
      p0(12)=pZ(3)/coe.vog;
      p0(14)=pZ(4)/coe.vog;
      p0(16:17)=pm(1:2);
      p0(19)=pm(3);
      p0(21)=pm(4);
    end
%
%  Set known kinematic terms in the A matrix.
%
    p0(4)=-g;
    p0(24)=1;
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
    ip=zeros(np,1);
%         beta  p   r   phi  da  dr  bias
    indx=[  1,      3,            6,   7,...
            8, 9,  10,       12, 13,  14,...
           15, 16, 17,       19, 20,  21,...
                                      28,...
                             33]';
%         beta  p   r   phi  ay
    ip(indx)=ones(length(indx),1);
%
%  Use equation-error parameter estimates for initial values.  
%
    if dopt==1
      [yY,pY,crbY,s2Y] = lesq([fdata(:,3)*d2r,fdata(:,73),fdata(:,16)*d2r,ones(npts,1)],fdata(:,62));
      [y1,p1,crb1,s21] = lesq([fdata(:,3)*d2r,fdata(:,[71,73]),fdata(:,[15,16])*d2r,ones(npts,1)],fdata(:,64));
      [yn,pn,crbn,s2n] = lesq([fdata(:,3)*d2r,fdata(:,[71,73]),fdata(:,[15,16])*d2r,ones(npts,1)],fdata(:,66));
      p0(1)=pY(1);
      p0(3)=pY(2);
      p0(6)=pY(3);
      p0(7)=pY(4);
      p0(8:10)=p1(1:3);
      p0(12:14)=p1(4:6);
      p0(15:17)=pn(1:3);
      p0(19:21)=pn(4:6);
    else
      [yY,pY,crbY,s2Y] = lesq([fdata(:,[3,7,16])*d2r,ones(npts,1)],fdata(:,12));
      pd=deriv(fdata(:,5)*d2r,dt);
      rd=deriv(fdata(:,7)*d2r,dt);
      [y1,p1,crb1,s21] = lesq([fdata(:,[3,5,7,15,16])*d2r,ones(npts,1)],pd);
      [yn,pn,crbn,s2n] = lesq([fdata(:,[3,5,7,15,16])*d2r,ones(npts,1)],rd);
%
%  Include the kinematic terms in the 
%  Yp and Yr parameters, for better identifiability.  
%
      p0(1)=pY(1)/coe.vog;
      p0(2)=coe.sa;
      p0(3)=pY(2)/coe.vog - coe.ca;
      p0(6)=pY(3)/coe.vog;
      p0(7)=pY(4)/coe.vog;
      p0(8:10)=p1(1:3);
      p0(12:14)=p1(4:6);
      p0(15:17)=pn(1:3);
      p0(19:21)=pn(4:6);
    end
%
%  Set the known kinematic terms in the A matrix.
%
    p0(4)=coe.dgdp;
    p0(23)=1;
    p0(24)=coe.tt;
  end
end
%
%  ims = 1 to use measured values 
%          for the corresponding state.
%      = 0 to use computed model values 
%          for the corresponding state.  
%
if nargin < 6 || isempty(ims)
  if runopt==1
%      x = [   vt, beta, alpha,   p,    q,    r,  phi,  the,  psi]
    ims=[       0,    1,    0,    1,    0,    1,    1,    0,    1];
  else
%      x = [   vt, beta, alpha,   p,    q,    r,  phi,  the,  psi]
    ims=[       1,    0,    1,    0,    1,    0,    0,    1,    0];
  end
end
%
%  imo = 1 to select the corresponding output
%          to be included in the model output.
%      = 0 to omit the corresponding output 
%          from the model output. 
%
if nargin < 7 || isempty(imo)
  if runopt==1
%    y = [   vt,  alpha,  q,   the,  ax,   az ]
    imo=[     0,    1,    1,    1,    0,    1 ];
  else
%    y = [  beta,   p,    r,  phi,   ay ]
    imo=[     1,    1,    1,    1,    1 ];
  end
end
%
%   x0 = initial state vector.  
%
%    x = [vt,beta,alpha,p,q,r,phi,the,psi]'
%
if nargin < 8
  if runopt==1
    x0=[fdata(1,2),fdata(1,[4,6,9])*d2r]';
  else
    x0=[fdata(1,[3,5,7,8])*d2r]';
  end
end
%
%   u0 = initial control vector.  
%
%    u = [el,ail,rdr]'
%
if nargin < 9
  if runopt==1
    u0=[fdata(1,[14,17])*d2r,1]';
  else
    u0=[fdata(1,[15,16])*d2r,1]';
  end
end
%
%  Labels for the model parameters.
%
if nargin < 10 || isempty(plab)
  if runopt==1
    if dopt==1
      plab=[ 'CXV ';'CXa ';'CXq ';'a14 ';'CXde';'CXdf';'CXo ';...
             'CZV ';'CZa ';'CZq ';'a24 ';'CZde';'CZdf';'CZo ';...
             'CmV ';'Cma ';'Cmq ';'a34 ';'Cmde';'Cmdf';'Cmo ';...
             'a41 ';'a42 ';'a43 ';'a44 ';'b41 ';'b42 ';'theo';...
             'Vb  ';'ab  ';'qb  ';'theb';'axb ';'azb '];
    else
      plab=[ 'XV  ';'Xa  ';'Xq  ';'a14 ';'Xde ';'Xdf ';'Xo  ';...
             'ZV  ';'Za  ';'Zq  ';'a24 ';'Zde ';'Zdf ';'Zo  ';...
             'MV  ';'Ma  ';'Mq  ';'a34 ';'Mde ';'Mdf ';'Mo  ';...
             'a41 ';'a42 ';'a43 ';'a44 ';'b41 ';'b42 ';'theo';...
             'Vb  ';'ab  ';'qb  ';'theb';'axb ';'azb '];
    end
  else
    if dopt==1
      plab=[ 'CYb ';'CYp ';'CYr ';'a14 ';'CYda';'CYdr';'CYo ';...
             'C1b ';'C1p ';'C1r ';'a24 ';'C1da';'C1dr';'C1o ';... 
             'Cnb ';'Cnp ';'Cnr ';'a34 ';'Cnda';'Cndr';'Cno ';...
             'a41 ';'a42 ';'a43 ';'a44 ';'b41 ';'b42 ';'phio';...
             'bb  ';'pb  ';'rb  ';'phib';'ayb '];
    else
      plab=[ 'Yb  ';'Yp  ';'Yr  ';'a14 ';'Yda ';'Ydr ';'Yo  ';...
             'Lb  ';'Lp  ';'Lr  ';'a24 ';'Lda ';'Ldr ';'Lo  ';... 
             'Nb  ';'Np  ';'Nr  ';'a34 ';'Nda ';'Ndr ';'No  ';...
             'a41 ';'a42 ';'a43 ';'a44 ';'b41 ';'b42 ';'phio';...
             'bb  ';'pb  ';'rb  ';'phib';'ayb '];
    end
  end
end
%
%     coe = cell structure:
%           coe.p0     = vector of initial parameter values.
%           coe.ip     = index vector to select estimated parameters.
%           coe.ims    = index vector to select measured states.
%           coe.imo    = index vector to select model outputs.
%           coe.x0     = initial state vector.
%           coe.u0     = initial control vector.
%           coe.fdata  = standard array of measured flight data, 
%                        geometry, and mass/inertia properties.  
%           coe.plab   = labels for the parameters.
%           coe.runopt = dynamic model flag:
%                        = 1 for longitudinal dynamics
%                        = 2 for lateral dynamics
%           coe.dopt   = dimensional parameters flag:
%                        = 1 for nondimensional parameters 
%                        = 2 for dimensional parameters
%
coe.p0=p0;
coe.ip=ip;
coe.ims=ims;
coe.imo=imo;
coe.x0=x0;
coe.u0=u0;
coe.fdata=fdata;
coe.plab=plab;
coe.runopt=runopt;
coe.dopt=dopt;
return
