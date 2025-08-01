function [zs,fco,rr,snr,b,f,wf,gv,sigab,nseab] = smoo(z,t,fc,lplot,auto,lco,lpo)
%
%  SMOO  Optimal global Fourier smoothing. 
%
%  Usage: [zs,fco,rr,snr,b,f,wf,gv,sigab,nseab] = smoo(z,t,fc,lplot,auto,lco,lpo);
%
%  Description:
%
%    Computes smoothed time series and noise covariance matrix
%    estimates from measured data, using global optimal Fourier smoothing.  
%    Signal cut-off frequency for the deterministic signal can be  
%    selected interactively, based on the Lanczos sine series
%    spectrum.  Inputs fc, lplot, auto, lco, and lpo are optional.  
%
%  Input:
%    
%      z = vector or matrix of column vector measured time series.
%      t = time vector, s.
%     fc = cutoff frequency in Hz for low pass filtering when auto=-1, 
%          otherwise this cutoff frequency only applies to the endpoints (default = 1.0).
%  lplot = plot flag:
%          = 1 for smoothing plots.
%          = 0 to skip the plots (default). 
%   auto = flag indicating type of operation:
%          =  1 for automatic  (no user input required, default).
%          =  0 for manual  (user input required).
%          = -1 to use fc as the overall cutoff frequency (no user input required).
%    lco = flag indicating type of frequency-domain cutoff:
%          =  1 for ideal (discontinuous) filter cutoff
%          =  0 for optimal Wiener filter cutoff, based on the data (default)
%    lpo = printed output flag:
%          =  1 for printed output (default)
%          =  0 for no printed output 
%
%  Output:
%
%     zs = vector or matrix of column vector smoothed time series.
%    fco = cutoff frequency, Hz.
%     rr = discrete noise covariance matrix estimate.
%    snr = signal-to-noise ratio.
%      b = Fourier sine series coefficients for 
%          detrended time series reflected about the origin.  
%      f = frequencies for the Fourier sine series coefficients, Hz.
%     wf = filter weights in the frequency domain.
%     gv = measured time series with endpoint discontinuities removed. 
%  sigab = frequency-domain model of the absolute Fourier sine coefficients
%          for the deterministic part of the measured time series.  
%  nseab = constant frequency-domain model of the absolute Fourier sine coefficients
%          for the random noise part of the measured time series.
%

%
%    Calls:
%      lsmep.m
%      fftsinser.m
%      mfilts.m
%      wnfilt.m
%      compzs.m
%      rrest.m
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%     14 Mar 1993 - Created and debugged, EAM.  
%     01 Aug 1999 - Modified for manual operation, EAM.
%     18 Jan 2000 - Modified plotting for SIDPAC GUI, EAM.
%     15 Sep 2000 - Modified to include option for  
%                   automatic Wiener filtering, EAM.
%     13 Nov 2007 - Changed dt calculation, EAM.
%     29 Oct 2009 - Added option auto=-1 to use fc as the 
%                   automatic overall cutoff frequency, 
%                   replaced xsmep with lsmep, removed call to freqcut,
%                   added lco filter cutoff option, EAM.
%     06 Nov 2011 - Added snr calculation and printed output, EAM.
%     11 Apr 2013 - Added printed output flag lpo, EAM.
%     24 May 2013 - Updated to use fftsinser.m, for speed, EAM.
%     24 Jan 2014 - Corrected snr calculation for multiple time series, EAM.
%     31 Oct 2014 - Corrected Wiener filter logic, 
%                   implemented updated wnfilt.m, EAM.
%     21 Nov 2017 - Corrected snr to characterize dynamic data only, EAM.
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
[npts,n]=size(z);
dt=t(2)-t(1);
%
%  Provide default inputs, if necessary.
%
if nargin < 7 || isempty(lpo)
  lpo=1;
end
if nargin < 6 || isempty(lco)
  lco=0;
end
if nargin < 5 || isempty(auto)
  auto=1;
end
if nargin < 4 || isempty(lplot)
  lplot=0;
end
if nargin < 3 || isempty(fc)
  fc=1.0;
end
if length(fc)~=n
  fc=fc(1)*ones(n,1);
end
if lplot==1 || auto==0
  smooFigH=figure('Units','normalized',...
                  'Position',[0.492 0.360 0.504 0.556],...
                  'Color',[0.8 0.8 0.8],...
                  'Name','Smoothing Plots',...
                  'NumberTitle','off',...
                  'ToolBar','none');
end
%
%  Smooth the endpoints. 
%
zsmep=lsmep(z);
%
%  Reflect the time history about the time origin,
%  and expand in a Fourier sine series.  
%
%  Original, slower code.
%
% [b,f,gv]=fsinser(zsmep,dt);
%
%  Faster code, using the FFT. 
%
[b,f,gv]=fftsinser(zsmep,dt);
%
%  Wiener filter code starts here.  
%
if auto <= 0
%
%  Automatic cutoff frequency selection.
%
  if auto == -1
    fco=fc;
  else
%
%  Manual cutoff frequency selection.
%
    fco=mfilts(b,f);
  end
%
%  Signal model is a cubic decrement with frequency, and
%  the noise model is a constant.  The magnitudes of the 
%  signal and noise models match at the cutoff frequency.  
%  No identification of signal or noise model is necessary
%  here because the cutoff frequency is specified by the user. 
%
  wf=zeros(npts,n);
  nseab=zeros(n,1);
  sigab=zeros(npts,n);
  for j=1:n,
    indx=find(f<=fco(j),1,'last');
    wf([1:indx],j)=ones(indx,1);
    if indx<npts
      nseab(j)=rms(b([indx+1:npts],j));
%
%  Signal model is the ideal cubic decrement function 
%  that intersects with the estimated noise level.
%
%  Replace the first frequency, which is zero, 
%  with the next adjacent frequency, 
%  to avoid divide by zero when computing the signal model.
%
      fab=[f(2);f(2:end)];
      sigab(:,j)=(nseab(j)*fco(j)^3)./(fab.^3);
    else
      nseab(j)=0;
    end
  end
%
%  Implement the Wiener filter.  
%
  if lco==0
    for j=1:n,
%
%  Protection for constant signal, for which norm(sigab(:,j))=0.
%
      if norm(sigab(:,j))>0
        wf(:,j)=(sigab(:,j).^2)./(sigab(:,j).^2 + nseab(j)^2);
      else
        wf(:,j)=ones(npts,1);
      end
    end
  end
else
%
%  Implement the Wiener filter.  
%
  wf=zeros(npts,n);
%
%  Automatic optimal Wiener filtering.
%
  [sigab,nseab]=wnfilt(b,f);
  for j=1:n,
%
%  Protection for constant signal, for which norm(sigab(:,j))=0.
%
    if norm(sigab(:,j))>0
      wf(:,j)=(sigab(:,j).^2)./(sigab(:,j).^2 + nseab(j)^2);
    else
      wf(:,j)=ones(npts,1);
    end
  end
%
%  Find cut-off frequency from the 
%  filter at half amplitude.  
%  Noise model is the rms value of 
%  the high-frequency sine series coefficients.
%
  fco=zeros(n,1);
  for j=1:n,
    indx=min(find(wf(:,j)>=0.5,1,'last'),npts);
    fco(j)=f(indx);
  end
%
%  Implement the ideal filter with the identified cutoff frequency
%  when lco~=0.
%
  if lco~=0
    wf=zeros(npts,n);
    for j=1:n,
      indx=find(f<=fco(j),1,'last');
      wf([1:indx],j)=ones(indx,1);
    end
  end
end
%
%  Construct the smoothed signals. 
%
%  Original, slower code.
%
% [zs,gvs]=compzs(zsmep,t,wf,b,f);
%
%  Faster code, using the FFT.
%
gvs=fftsinser(wf.*b,dt,-1);
%
%  Replace the removed time-domain trend.
%
iv=[0:1:npts-1]'/(npts-1);
zs=gvs + ones(npts,1)*zsmep(1,:) + iv*(zsmep(npts,:)-zsmep(1,:));
%
%  Estimate the noise variances.  
%
rr=rrest(z,zs);
%
%  Compute signal-to-noise ratios.
%
%  Use detrended smoothed time series 
%  for the signals, so that bias and trend do 
%  not affect computed signal-to-noise ratios. 
%  Remove the mean value from the detrended signal,
%  so that signal-to-noise ratio characterizes dynamic data only. 
%
snr=rms(gvs-ones(npts,1)*mean(gvs))'./sqrt(diag(rr));
snr=cvec(snr);
%
%  Diagnostic plots.
%
if lplot==1,
  for j=1:n,
    fprintf('\n\n\n Plots for Signal # %i',j),
    clf;
    subplot(3,1,1),plot(t,z(:,j)),ylabel('z'),grid on,
    subplot(3,1,2),plot(t,zs(:,j)),ylabel('zs'),grid on,
    subplot(3,1,3),plot(t,z(:,j)-zs(:,j)),ylabel('z-zs'),
    xlabel('time  (s)'),grid on,
    if lpo==1
      fprintf('\n\n Estimated signal-to-noise is %4.1f ',snr(j)),
      fprintf('\n Frequency cut-off at %4.1f Hz ',fco(j));
    end
    fprintf('\n\n Press any key to continue ... '),pause,
  end
  fprintf('\n\n'),
  close(smooFigH),
else
  for j=1:n,
    if lpo==1
      fprintf('\n\n\n For Signal # %i',j),
      fprintf('\n\n Estimated signal-to-noise is %4.1f ',snr(j)),
      fprintf('\n Frequency cut-off at %4.1f Hz ',fco(j));
    end
  end
  if lpo==1
    fprintf('\n\n'),
  end
end
return
