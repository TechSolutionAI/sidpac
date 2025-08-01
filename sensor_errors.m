function [fdata,nindx,snr,siglabels] = sensor_errors(fdatao,nselev,lnse)
%
%  SENSOR_ERRORS  Adds random sensor errors to simulation outputs.
%
%  Usage: [fdata,nindx,snr,siglabels] = sensor_errors(fdatao,nselev,lnse);
%
%  Description:
%
%    Corrupts aircraft responses in fdata using Gaussian random noise 
%    with standard deviation equal to nselev times the root mean square
%    value of each signal.  If lnse=1, the noise level multiplies the 
%    root mean square value of the variation for each signal about its 
%    mean value, so that the noise level applies only to the variation 
%    in each signal.  If nselev is empty or omitted, random noise levels 
%    estimated from T2 flight 17 are used.  
%
%  Input:
%
%       fdatao = flight data array in standard configuration.
%       nselev = noise level in terms of the root mean square values
%                of the columns of fdatao.  For example, if nselev=0.1, 
%                then the signal-to-noise ratio columns of fdata will be 10 to 1. 
%                If nselev is empty or omitted, random noise levels 
%                estimated from T2 flight 17 (smooth air) are used.  
%         lnse = noise level flag (optional):
%                = 0 for nselev applied to rms of columns of fdatao (default)
%                = 1 for nselev applied to rms of the variation of columns of fdatao
%
%  Output:
%
%        fdata = flight data array in standard configuration, with sensor errors applied.  
%        nindx = fdata channel numbers with relative noise levels specified by nselev.  
%          snr = signal-to-noise ratio of the fdata channels specified by nindx.
%    siglabels = matrix of labels for the noisy signals, including units.
%

%
%    Calls:
%      cvec.m
%      buzz.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      20 Dec 2012 - Created and debugged, EAM.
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
[npts,n]=size(fdatao);
if nargin < 3 || isempty(lnse)
  lnse=0;
end
%
%  nselev indices:
%      1 2 3 4 5 6 7 8  9 10 11 12 13 14
nindx=[2,3,4,5,6,7,8,9,10,11,12,13,27,30]';
%
%  If nselev is not specified, use estimates of noise  
%  levels from T2 flight 17, using 3 Hz cutoff frequency.  
%
if nargin < 2 || isempty(nselev)
  lnse=1;
  nselev=zeros(14,1);
  nselev(1)=0.05;     % ft/s, airspeed noise level.
  nselev(2)=0.025;    % deg, sideslip angle noise level.
  nselev(3)=0.025;    % deg, angle of attack noise level.
  nselev(4)=0.25;     % deg/s, roll rate noise level.
  nselev(5)=0.25;     % deg/s, pitch rate noise level.
  nselev(6)=0.25;     % deg/s, yaw rate noise level.
  nselev(7)=0.02;     % deg, Euler roll angle noise level.
  nselev(8)=0.02;     % deg, Euler pitch angle noise level.
  nselev(9)=0.02;     % deg, Euler yaw angle noise level.
  nselev(10)=0.004;   % g,  x-axis acclerometer noise level.
  nselev(11)=0.004;   % g,  y-axis acclerometer noise level.
  nselev(12)=0.004;   % g,  z-axis acclerometer noise level.
  nselev(13)=0.01;    % lbf/ft2, dynamic pressure noise level.
  nselev(14)=3.00;    % ft, altitude noise level.  
%
%  Make the noise levels relative to the variation, because lnse=1.
%
  fdrms=rms(fdatao(:,nindx)-ones(npts,1)*mean(fdatao(:,nindx)))';
  nselev=nselev./fdrms;
else
  nselev=cvec(nselev);
end
%
%  Add the white noise.
%
fdata=fdatao;
fdata(:,nindx)=buzz(fdatao(:,nindx),nselev,lnse);
snr=ones(length(nselev),1)./nselev;
%
%  Labels.
%
fds=fds_init;
siglabels=cell(length(nindx),1);
for j=1:length(nindx),
  siglabels(j)=cellstr([char(fds.varlab(nindx(j))),char(fds.varunits(nindx(j)))]);
end
return
