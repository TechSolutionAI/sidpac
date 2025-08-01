function [corlm,sx,xn] = corx(x,ctr)
%
%  CORX  Computes the normalized regressor correlation matrix.  
%
%  Usage: [corlm,sx,xn] = corx(x,ctr);
%
%  Description:
%
%    Computes the normalized regressor matrix xn and 
%    the normalized regressor correlation matrix corlm 
%    from the input regressor matrix x.  Input ctr
%    determines whether the regressors are centered 
%    about the mean value (ctr=0) or the initial 
%    value (ctr=1, default).  The normalized 
%    correlation matrix is an indication of the 
%    conditioning of the least squares linear 
%    regression parameter estimation problem.  
%    This routine works for real or complex data.  
%
%  Input:
%    
%       x = matrix of column regressors.
%     ctr = regressor centering option (optional):
%           = 0 for mean value centering.
%           = 1 for initial value centering (default).
%
%  Output:
%
%    corlm = normalized regressor correlation matrix.
%       sx = vector of regressor standard deviations.
%       xn = normalized regressor matrix.
%

%
%    Author:  Eugene A. Morelli
%
%    Calls:
%      None
%
%    History:  
%      07 Oct 2000 - Created and debugged, EAM.
%      16 Sep 2001 - Modified to use mean or initial value 
%                     centering, dropped z calculations, EAM.  
%      02 Jul 2002 - Changed name to corx.m, EAM.
%      30 Jul 2009 - Modified to also work for complex data, EAM.
%      19 Feb 2012 - Removed redundant output xtxn, EAM.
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
[npts,n]=size(x);
%
%  Centering option.
%
if nargin < 2 || isempty(ctr)
  ctr=1;
end
%
%  Center the regressors.
%
if ctr==0
  xbar=mean(x);
else
%
%  Use initial value instead of mean value, 
%  to account for the fact that the variation 
%  of the measured output and the regressors 
%  should be about the trim values, and not 
%  about the mean values.  Also, the variations 
%  about the mean are generally not balanced 
%  or symmetric. 
%
  xbar=x(1,:);
end
%
%  Center the data and scale for number of data points.
%
xn=(x-ones(npts,1)*xbar)/sqrt(npts-1);
%
%  Compute xn covariance matrix.
%
cvar=real(xn'*xn);
sx=sqrt(diag(cvar));
%
%  Normalize the centered data by the standard deviations.
%
xn=xn./(ones(npts,1)*sx');
%
%  Correlation matrix and data for the normalized regression problem.
%
corlm=real(xn'*xn);
return
