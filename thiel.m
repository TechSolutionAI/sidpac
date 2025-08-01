function thm = thiel(y,z)
%
%  THIEL  Computes the Thiel inequality coefficient.
%
%  Usage: thm = thiel(y,z);
%
%  Description:
%
%    Computes the Thiel inequality coefficient thm, which measures the 
%    accuracy of the model output y as a predictor for the measured output z.  
%
%    Values of tm can be interpreted as:
%      thm = 1 when y is no better than a simple constant model.
%      thm = 0 when y is a perfect predictor of z.
%
%    The value of thm approximately equals 0.5*(rms(z-y)/rms(y)) or
%    1/(2*snr), where snr is the signal-to-noise ratio of z.  
%
%
%    This routine works for real or complex data.  
%
%  Input:
%    
%      y = model output vector or matrix.
%      z = measured output vector or matrix.
%
%  Output:
%
%    thm = Thiel inequality coefficient metric.
%
%    thm = rms(z-y)/(rms(y)+rms(z));
% 

%
%    Calls:
%      rms.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      10 Dec 2012 - Created and debugged, EAM.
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
[mpts,m]=size(y);
if npts~=mpts || n~=m
  error('Size mismatch between y and z')
end
thm=rms(z-y)./(rms(z)+rms(y));
return
