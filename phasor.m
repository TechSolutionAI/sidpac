function [mag,ph] = phasor(x)
%
%  PHASOR  Computes magnitude and phase angle of complex numbers.  
%
%  Usage: [mag,ph] = phasor(x);
%
%  Description:
%
%    Converts a vector of complex numbers (x) into 
%    magnitude (mag) and phase angle (phase) vectors.
%
%  Input:
%
%      x = scalar or vector of complex numbers.
%
%  Output:
%
%    mag = magnitude.
%     ph = phase angle, deg.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      04 Nov 1997 - Created and debugged, EAM.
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
mag=sqrt(real(x).^2 + imag(x).^2);
ph=(180/pi)*atan2(imag(x),real(x));
return
