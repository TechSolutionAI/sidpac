%
%  LR_COR  Corrects equation-error standard errors for colored residuals. 
%
%  Calling GUI: lr_gui.m
%
%  Usage: lr_cor;
%
%  Description:
%
%    Corrects equation-error standard errors for colored residuals. 
%
%  Input:
%    
%      X = matrix of column regressors.
%      Z = measured output vector.
%
%  Output:
%
%    crb = estimated parameter covariance matrix, 
%          corrected for colored residuals.
%   crbo = estimated parameter covariance matrix, 
%          conventional calculation.
%

%
%    Calls:
%      r_colores.m
%      model_disp.m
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
%  Check to be sure that regressors and a measured output
%  have been specified.
%
if exist('X','var') && exist('Z','var') 
  guiH=guidata(gcf);
  zcol=get(guiH.output_popup,'Value');
  xnames=get(guiH.regressor_listbox,'String');
  n=size(xnames,1);
  xnames=cellstr(strvcat(char(xnames),'  bias  '));
  ip=10.^[0:n]';
%
%  Standard error corrections for colored residuals.
%
  tic,
  fprintf('\n\n Working ... \n\n'),
  [crb,crbo] = r_colores([X,ones(size(X,1),1)],Z(:,zcol));
  serro=sqrt(diag(crbo));
  serr=sqrt(diag(crb));
  toc,
%
%  Print out the results.
%
  fprintf('\n\n Equation-Error Parameter Estimates:\n'),
  fprintf(' ------------------------------------'),
  model_disp(p,serr,ip,xnames);
  fprintf('\n Done\n\n');
end
return
