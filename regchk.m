function [reg,cor,snr,xs,xtf] = regchk(x,t,ldtrend)
%
%  REGCHK  Check model regressors for correlation and signal-to-noise ratio.  
%
%  Usage: [reg,cor,snr,xs,xtf] = regchk(x,t,ldtrend);
%
%  Description:
%
%    Checks suitability of the column vectors in x
%    for use in a regression model by evaluating
%    correlations and signal-to-noise ratios. 
%    Input flag ldtrend controls detrending for 
%    the columns of x.  
%
%  Input:
%
%         x = matrix of column vector regressors.
%         t = time vector, s.
%   ldtrend = detrend flag (optional):
%             = 0 for no detrending (default)
%             = 1 for detrend of each regressor
%
%  Output:
%
%       reg = matrix of indices for the pairwise correlated regressors (in each row).  
%       cor = pairwise correlation values in descending absolute value.  
%       snr = vector of signal-to-noise ratios for each regressor.
%        xs = matrix of column vector smoothed regressors.
%       xtf = trend functions of time based on column vectors of x.
%

%
%    Calls:
%      cubic_dtrend.m
%      regcor.m
%      compsnr.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      06 Nov 2011 - Created and debugged, EAM.
%      09 Feb 2012 - Modified and updated to include snr check, EAM.
%      24 Aug 2015 - Changed snr lower limit from 4 to 3, EAM.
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
if nargin < 3 || isempty(ldtrend)
  ldtrend=0;
end
%
%  Detrend the regressors if ldtrend > 0.
%
if ldtrend > 0
  xd = detrend(x);
  xtf = x-xd;
%   [xd,xtf] = cubic_dtrend(x,t);
else
  xd=x;
  xtf=zeros(npts,n);
end
%
%  Compute regressor pairwise correlations.
%
[reg,cor] = regcor(xd,0);
%
%  Pairwise correlation check.
%
pchk=find(abs(cor)>0.9);
if isempty(pchk)
  fprintf('\n Pairwise correlation check OK '),
else
  fprintf('\n\n Pairwise correlation check failure: '),
  fprintf('\n\n  Reg. No.    Reg. No.     Correlation\n')
  fprintf('  --------    --------     -----------\n')
  for j=1:length(pchk)
    if cor(pchk(j)) < 0.0
      fprintf('     %2i         %2i          %6.4f \n',reg(pchk(j),1),reg(pchk(j),2),cor(pchk(j)))
    else
      fprintf('     %2i         %2i           %6.4f \n',reg(pchk(j),1),reg(pchk(j),2),cor(pchk(j)))
    end
  end
end
%
%  Compute signal-to-noise ratios.
%
[snr,xs] = compsnr(xd,t);
%
%  Signal-to-noise check.
%
snchk=find(abs(snr) < 3);
if isempty(snchk)
  fprintf('\n Signal-to-noise check OK \n\n'),
else
  fprintf('\n Signal-to-noise check failure: '),
  fprintf('\n\n  Reg. No.    Signal-to-Noise Ratio\n')
  fprintf('  --------    ---------------------\n')
  for j=1:length(snchk)
    fprintf('     %2i              %6.3f \n',snchk(j),snr(snchk(j))),
  end
  fprintf('\n')
end
return
