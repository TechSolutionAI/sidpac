%
%  DCMP_COR  Corrects output-error standard errors for colored residuals.
%
%  Calling GUI: dcmp_gui.m
%
%  Usage: dcmp_cor;
%
%  Description:
%
%    Corrects output-error standard errors for colored residuals. 
%
%  Input:
%    
%   dsname = name of the file that computes the model outputs.
%       pc = vector of estimated instrumentation error parameter values.
%       uc = matrix of column vector inputs = [ax,ay,az,p,q,r].
%        t = time vector.
%      x0c = state vector initial condition for data compatibility analysis.
%       cc = cell structure:
%            cc.p0c    = p0c    = vector of initial parameter values.
%            cc.ipc    = ipc    = index vector to select estimated parameters.
%            cc.ims    = ims    = index vector to select measured states.
%            cc.imo    = imo    = index vector to select model outputs.
%            cc.x0c    = x0c    = initial state vector.
%            cc.fdata  = fdata  = standard array of measured flight data, 
%                                 geometry, and mass/inertia properties.  
%            cc.pclab  = pclab  = labels for the parameters.
%       zc = matrix of column vector measured outputs = [vt,beta,alpha,phi,the,psi].
%
%  Output:
%
%      crb = estimated parameter covariance matrix, 
%            corrected for colored residuals.
%     crbo = estimated parameter covariance matrix, 
%            conventional calculation.
%

%
%    Calls:
%      m_colores.m
%      dcmp.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      27 Mar 2018 - Created and debugged, EAM.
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
%  Check to be sure that output-error
%  parameter estimation has been done.  
%
if exist('pc','var')
%
%  Get run parameters from data structure cc.
%
  imo=find(cc.imo);
  pcindx=find(cc.ipc);
  pclab=cc.pclab;
%
%  Standard error corrections for colored residuals.
%
  tic,
  fprintf('\n\n Working ... \n\n'),
  [crbc,crbco] = m_colores('dcmp',pc,uc,t,x0c,cc,zc(:,imo));
  serrco=sqrt(diag(crbco));
  serrc=sqrt(diag(crbc));
  toc,
%
%  Print out the results.
%
  np=length(pcindx);
  fprintf('\n\n   Estimated Instrumentation Error Parameters:\n'),
  fprintf('   -------------------------------------------\n'),
  for j=1:np,
    fprintf('\n   %s = %7.4f  +/- %7.4f \n',...
            pclab(pcindx(j),:),pc(j),sqrt(diag(crbc(j,j)))),
  end
  fprintf('\n\n Done\n\n');
end
return
