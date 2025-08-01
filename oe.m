function [y,p,crb,rr,cost] = oe(dsname,p0,u,t,x0,c,z,auto,crb0,del,svlim)
%
%  OE  Output-error parameter estimation in the time domain.  
%
%  Usage: [y,p,crb,rr,cost] = oe(dsname,p0,u,t,x0,c,z,auto,crb0,del,svlim);
%
%  Description:
%
%    Computes the output-error estimate of parameter vector p,
%    the Cramer-Rao bound matrix crb, the discrete noise 
%    covariance matrix rr, and the model output y using 
%    modified Newton-Raphson optimization.  
%    The dynamic system is specified in an m-file or mex-file 
%    named dsname.  Inputs crb0, auto, del, and svlim are optional.  
%
%  Input:
%
%  dsname = name of the file that computes the model outputs.
%      p0 = initial vector of parameter values.
%       u = input vector or matrix.
%       t = time vector.
%      x0 = state vector initial condition.
%       c = constants passed to dsname.
%       z = measured output vector or matrix.
%    auto = flag indicating type of operation:
%           = 1 for automatic  (no user input required, default).
%           = 0 for manual  (user input required).
%    crb0 = parameter covariance matrix for p0 (optional).
%     del = vector of parameter perturbations 
%           in fraction of nominal value (optional).
%   svlim = minimum singular value ratio for matrix inversion (optional).
%
%  Output:
%
%       y = model output vector or matrix.
%       p = vector of parameter estimates.
%     crb = estimated parameter covariance matrix.
%      rr = discrete measurement noise covariance matrix estimate. 
%    cost = cost function value.
%

%
%    Calls:
%      cvec.m
%      estrr.m
%      mnr.m
%      compcost.m
%      simplex.m
%      misvd.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      18 Nov 1996 - Created and debugged, EAM.
%      28 Oct 2000 - Modified to handle p0 row vector, EAM.
%      29 Oct 2000 - Modified to compute new cost costn 
%                    without re-computing yn, EAM. 
%      22 Nov 2000 - Cleaned up printed output, EAM.
%      07 Sep 2001 - Re-ordered last three inputs, EAM. 
%      28 Oct 2001 - Added crb0, EAM.
%      04 Nov 2012 - Removed file output, EAM.
%      14 Sep 2016 - Modified for changed operation of fprintf.m, EAM.
%      19 Jul 2017 - Added cost output, EAM.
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
%  Initialization.
%
iter=1;
itercnt=0;
maxitercnt=500;
[npts,no]=size(z);
p0=cvec(p0);
np=length(p0);
if nargin < 11 || isempty(svlim)
  svlim=eps*npts;
end
if svlim <= 0
  svlim=eps*npts;
end
if nargin < 10 || isempty(del)
  del=0.01*ones(np,1);
end
if nargin < 9 || isempty(crb0)
  crb0=zeros(np,np);
  M0=zeros(np,np);
else
  crb0=diag(diag(crb0));
  M0=misvd(crb0);
end
if nargin < 8 || isempty(auto)
  auto=1;
end
y=eval([dsname,'(p0,u,t,x0,c)']);
rr=estrr(y,z);
pctrr=100*ones(no,1);
p=p0;
%
%  Optimization loop.
%
while (iter > 0)&&(itercnt < maxitercnt),
  iter=iter - 1;
%
%  Modified Newton-Raphson.
%
  [infomat,djdp,cost]=mnr(dsname,p,u,t,x0,c,del,y,z,rr);
%
%  Add the a priori contributions.
%
  infomat=infomat+M0;
  djdp=djdp-M0*(p-p0);
  cost=cost+0.5*(p-p0)'*M0*(p-p0);
  [U,S,V]=svd(infomat);
%   fprintf('\n SINGULAR VALUES: \n');
  svmax=S(1,1);
  for j=1:np,
%     fprintf('     singular value %3.0f = %13.6e \n',j,S(j,j));
    if S(j,j)/svmax < svlim
      S(j,j)=0.0;
      fprintf(' SINGULAR VALUE %3.0f DROPPED \n',j);
    else
      S(j,j)=1/S(j,j);
    end
  end
%  crb=inv(infomat);
  crb=V*S*U';
  dp=crb*djdp;
  pn=p+dp;
  [costn,yn]=compcost(dsname,pn,u,t,x0,c,z,rr,p0,M0);
  fprintf('\n iteration number %4.0f \n',itercnt);
  fprintf('\n   current cost  = %13.6e \n',cost);
  fprintf('   mnr step cost = %13.6e \n',costn);
  fprintf('\n     parameter      update      std. error       djdp    \n');
  fprintf('     ---------      ------      ----------       ----    \n');
%
%  Print out the current data for the estimated parameters.  
%  Line up the numbers accounting for any negative signs.  
%
  for j=1:np,
    if p(j) < 0.0 && verLessThan('matlab','8.4')
      fprintf('  %11.4e',p(j));
    else
      fprintf('   %11.4e',p(j));
    end
    if dp(j) < 0.0 && verLessThan('matlab','8.4')
      fprintf('  %11.4e',dp(j));
    else
      fprintf('   %11.4e',dp(j));
    end
    fprintf('   %11.4e',sqrt(crb(j,j)));
    if djdp(j) < 0.0 && verLessThan('matlab','8.4')
      fprintf('   %11.4e   \n',djdp(j));
    else
      fprintf('    %11.4e   \n',djdp(j));
    end
%     fprintf('   %11.4e   %11.4e   %11.4e   %11.4e   \n',...
%                   p(j),   dp(j), sqrt(crb(j,j)), djdp(j));
  end
  fprintf('\n');
%
%  If Modified Newton-Raphson diverges, switch to simplex.
%
  if abs(costn) > 1.01*abs(cost)
    fprintf('\n MODIFIED NEWTON-RAPHSON DIVERGED -> SWITCH TO SIMPLEX \n');
    [costn,yn,pn]=simplex(dsname,p,u,t,x0,c,del,z,rr,p0,M0);
  end
%
%  Check convergence criteria at decision point (iter=0).
%
  if iter <= 0
%
%  Discrete noise covariance matrix estimate.
%
    krr=0;
    for j=1:no,
      if abs(pctrr(j))<=5.0
        krr=krr + 1;
      end
    end
%
%  Parameter estimates and cost gradient.
%
    kp=0;
    kslp=0;
    for j=1:np,
      if abs(dp(j)) < 0.0001
        kp=kp + 1;
      end
      if abs(djdp(j)) < 0.05
        kslp=kslp + 1;
      end
    end
%
%  Cost.
%
    kj=0;
    if abs((costn-cost)/cost) < 0.001
      kj=1;
    end
    if (krr==no)&&(kp==np)&&(kslp==np)&&(kj==1)
      fprintf('\n\n CONVERGENCE CRITERIA SATISFIED \n');
    end
%
%  Manual operation.
%
    if auto~=1
%
%  Prompt user for more parameter estimation iterations.
%
      iter=input(' NUMBER OF ADDITIONAL ITERATIONS (0 to quit) ');
      iter=round(iter);
      if iter > 1000
        iter=1000;
      end
%
%  Prompt user for a dicrete noise covariance matrix estimation.
%
      if iter > 0
        ans=input(' UPDATE THE RR MATRIX ?  (y/n) ','s');
        if (ans=='y')||(ans=='Y')
          rrn=estrr(yn,z);
          pctrr=100*diag(rrn-rr)./diag(rr);
          rr=rrn;
          fprintf('\n\n');
          fprintf(' output   rms error     rr inverse   percent change \n');
          fprintf(' ------   ---------     ----------   -------------- \n');
%
%  Print out the current data for the estimated noise covariance matrix.  
%  Line up the numbers accounting for any negative signs.  
%
          for j=1:no,
            fprintf('  %3.0f    %11.4e   %11.4e',j, sqrt(rr(j,j)), 1/rr(j,j));
            if pctrr(j) < 0.0 && verLessThan('matlab','8.4')
              fprintf('   %11.4e   \n', pctrr(j));
            else
              fprintf('    %11.4e   \n', pctrr(j));
            end
%             fprintf('  %3.0f   %11.4e   %11.4e    %11.4e   \n',...
%                           j, sqrt(rr(j,j)), 1/rr(j,j), pctrr(j));
          end
          fprintf('\n');
%
%  Compute the cost for yn and pn.
%
          vv=inv(rr);
          costn=0.0;
          v=z-yn;
%
%  The operator .' means transpose without complex conjugation.
%
          for i=1:npts,
            costn=costn + conj(v(i,:))*vv*v(i,:).';
          end
%
%  Get rid of imaginary round-off error.
%
          costn=0.5*real(costn);
%
%  Add the a priori contribution.
%
          costn=costn + 0.5*(pn-p0)'*M0*(pn-p0);
        end
      end
    else
%
%  Automatic operation.
%
      if (kp==np)&&(kslp==np)&&(kj==1)
        if (krr~=no)
          rrn=estrr(yn,z);
          pctrr=100*diag(rrn-rr)./diag(rr);
          rr=rrn;
          fprintf('\n\n');
          fprintf(' output   rms error     rr inverse   percent change \n');
          fprintf(' ------   ---------     ----------   -------------- \n');
%
%  Print out the current data for the estimated noise covariance matrix.  
%  Line up the numbers accounting for any negative signs.  
%
          for j=1:no,
            fprintf('  %3.0f    %11.4e   %11.4e',j, sqrt(rr(j,j)), 1/rr(j,j));
            if pctrr(j) < 0.0 && verLessThan('matlab','8.4')
              fprintf('   %11.4e   \n', pctrr(j));
            else
              fprintf('    %11.4e   \n', pctrr(j));
            end
%             fprintf('  %3.0f   %11.4e   %11.4e    %11.4e   \n',...
%                            j, sqrt(rr(j,j)), 1/rr(j,j), pctrr(j));
          end
          fprintf('\n');
%
%  Compute the cost for yn and pn.
%
          vv=inv(rr);
          costn=0.0;
          v=z-yn;
%
%  The operator .' means transpose without complex conjugation.
%
          for i=1:npts,
            costn=costn + conj(v(i,:))*vv*v(i,:).';
          end
%
%  Get rid of imaginary round-off error.
%
          costn=0.5*real(costn);
%
%  Add the a priori contribution.
%
          costn=costn + 0.5*(pn-p0)'*M0*(pn-p0);
          iter=5;
        else
          iter=0;
        end
      else
        iter=2;
      end
    end
  end
  y=yn;
  p=pn;
  cost=costn;
  itercnt=itercnt + 1;
end
rr=estrr(y,z);
[infomat,djdp,cost]=mnr(dsname,p,u,t,x0,c,del,y,z,rr);
%
%  Add the a priori contributions.
%
infomat=infomat+M0;
djdp=djdp-M0*(p-p0);
cost=cost+0.5*(p-p0)'*M0*(p-p0);
%crb=inv(infomat);
crb=misvd(infomat);
return
