function [sigab,nseab] = wnfilt(b,f)
%
%  WNFILT  Identifies signal and noise models for the optimal Wiener filter. 
%
%  Usage: [sigab,nseab] = wnfilt(b,f);
%
%  Description:
%
%    Identifies signal and noise models for the optimal Wiener filter 
%    from sine series coefficient data computed using the 
%    Lanczos method for spectral estimation.  
%
%  Input:
%    
%      b = vector or matrix of Fourier sine series coefficients 
%          for detrended time histories reflected about the origin.  
%      f = frequencies for the Fourier sine series coefficients, Hz.
%
%  Output:
%
%    sigab = vector or matrix frequency domain model of the
%            absolute Fourier sine coefficients for the 
%            deterministic part of the measured time histories.  
%    nseab = scalar or vector of the constant frequency domain  
%            model of the absolute Fourier sine coefficients for 
%            the random noise part of the measured time histories.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      31 Oct 2014 - Created and debugged, EAM.
%      02 Jun 2015 - Applied scaling when identifying signal and noise models, EAM.
%      20 Jan 2018 - Tied frequency range search to fraction of maximum frequency, EAM.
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
%
%  Frequency range for signal and noise model = (fmin, fmin + fband].  
%
fmin=0;
%
%  Oversampling should be at least a factor of 5 for data smoothing. 
%
fband=round(max(f)/5);
findx=find(f>fmin & f<=fmin+fband);
ab=abs(b(findx,:));
fab=f(findx);
%
%  Find signal model by changing k until 
%  the error fraction target eft of the total signal energy 
%  is excluded by the signal model k/f.^3.
%
iloop=zeros(n,1);
sigab=zeros(npts,n);
fm3=1./(fab.^3);
k=zeros(n,1);
dk=0.01;
eflim=0.15*ones(n,1);
scf=ones(n,1);
nseab=zeros(n,1);
for j=1:n,
  ef=1;
%
%  Start after the highest peak, to get 
%  nearer to the tail of the cubic decrement 
%  when identifying the signal model.  
%
  [p1,i1]=max(ab(:,j));
  findx=[i1+1:max(findx)]';
%
%  Scale the Fourier coefficients, so that 
%  the increasing k value in the signal model 
%  will be reasonable, even for signals 
%  with very large or very small magnitudes.  
%  The Wiener filter calculation uses
%  ratios of the signal and noise models, so this
%  scaling does not affect the Wiener filter values.  
%
  scf(j)=rms(ab(i1,j));
  ab(:,j)=ab(:,j)/scf(j);
%
%  Total signal energy near the tail.
%
  te=sum(ab(:,j).*ab(:,j));
  while ef > eflim(j)
%
%  Signal model = k/(f.^3).
%
    k(j)=k(j)+dk;
    sindx=find((ab(:,j)-k(j)*fm3)>0);
    se=sum(ab(sindx,j).*ab(sindx,j));
    ef=se/te;
%     fprintf('\n\nEnergy fraction = %f \n\n',ef),
    iloop(j)=iloop(j)+1;
  end
  sigab([2:npts],j)=k(j)./(f(2:npts).^3);
  sigab(1,j)=sigab(2,j);
%
%  Noise model = constant.
%
%  Slope of negative one when f=(3*k)^(0.25).
%  Find the frequency cutoff value for the noise model calculation 
%  using a tangent line at the frequency where sigab has slope = -1
%  projected to the intersection with the frequency axis.  
%
%  Frequency where sigab has slope = -1.
%
  fn1=(3*k(j))^0.25;
  fn1indx=find(fab>fn1,1);
%
%  Project tangent line at frequency where sigab has slope = -1 
%  to the intersection with the frequency axis and 
%  continue over the fband bandwidth to identify the noise model.
%
  fstart=fab(fn1indx) + sigab(fn1indx,j);
  nindx=find(fab>fstart & fab<=(fstart+fband));
%
%  Compute the noise model constant. 
%
  nseab(j)=rms(ab(nindx,j));
%
%  Restore the original scaling for the signal and noise models,
%  so that diagnostic plots can be made easily.
%
  sigab(:,j)=sigab(:,j)*scf(j);
  nseab(j)=nseab(j)*scf(j);
%
%  Diagnostic plot.
%
%   plot(fab,ab(:,j),fab,sigab(:,j),fab,nseab(j)*ones(length(fab),1),'--'),
%   grid on,axis([0 4 0 10]),
end
return
