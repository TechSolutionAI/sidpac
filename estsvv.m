function svv = estsvv(Y,Z,t)
%
%  ESTSVV  Computes an estimate of the measurement noise spectral density matrix.  
%
%  Usage: svv = estsvv(Y,Z,t);
%
%  Description:
%
%    Computes the power spectral density estimate for the
%    measurement noise (output residuals) in the frequency domain.
%
%  Input:
%    
%    Y = model output vector in the frequency domain.
%    Z = measured output vector in the frequency domain.
%    t = time vector.
%
%  Output:
%
%    svv = measurement noise power spectral density matrix estimate.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      15 May 1999 - Created and debugged, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
%      29 Oct 2014 - Implemented uncorrelated residuals, EAM.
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
dt=t(2)-t(1);
v=Z-Y;
svv=dt*(v'*v);
%
%  Assume uncorrelated residuals.
%
svv=diag(diag(svv));
return
