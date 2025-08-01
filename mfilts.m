function fco = mfilts(b,f)
%
%  MFILTS  Gets the manually-selected cutoff frequencies.  
%
%  Usage: fco = mfilts(b,f);
%
%  Description:
%
%    Gets the analyst selections for signal cutoff frequencies.
%
%  Input:
%    
%      b = vector or matrix of Fourier sine series coefficients 
%          for detrended time histories reflected about the origin.  
%      f = vector of frequencies for the Fourier sine series 
%          coefficients, Hz.
%
%  Output:
%
%    fco = scalar or vector of cutoff frequencies, Hz.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      06 Aug 1999 - Created and debugged, EAM.
%      18 Jan 2000 - Modified plotting for SIDPAC GUI, EAM.
%      28 Oct 2009 - Updated for speed, changed output to fco, EAM.
%      17 Jun 2013 - Changed name from mfilt.m to mfilts.m, EAM.
%      03 Nov 2014 - Implemented frequency index limits, EAM.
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
[npts,n]=size(b);
ab=abs(b);
df=f(2)-f(1);
clf;
fco=max(f)*ones(n,1);
for j=1:n,
  fprintf(1,'\n\n Analysis for Signal # %i\n',j)
  plot(f,ab(:,j)),grid on,
  fprintf('\n\n Select upper limit for the abscissa \n');
  [xul,py]=ginput(1);
  set(gca,'XLim',[-Inf,xul])
  fprintf('\n\n Select frequency cut-off ')
  fprintf('\n (end of large components) \n');
  [scof,py]=ginput(1);
  scofi=min(max(1,round(scof/df)),npts);
  fco(j)=f(scofi);
end
return
