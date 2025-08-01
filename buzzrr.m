function [z,nse] = buzzrr(y,rr)
%
%  BUZZRR  Adds white noise to time series.
%
%  Usage: [z,nse] = buzzrr(y,rr);
%
%  Description:
%
%    Corrupts columns of y using white Gaussian random noise 
%    with standard deviation equal to sqrt(diag(rr)).  
%
%  Input:
%
%        y = matrix of column vector time series.
%       rr = discrete noise covariance matrix.
%
%  Output:
%
%        z = matrix of column vector time series of y with 
%            added Gaussian white noise with standard deviations
%            equal to sqrt(diag(rr)). 
%      nse = matrix of column vector white noise sequences.  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      07 Sep 2006 - Created and debugged, EAM.
%      30 Jan 2007 - Added optional lnse input, EAM.
%      09 Jul 2009 - Modified to add noise directly, 
%                    added nse output, EAM.
%      02 Jul 2015 - Updated random number seed syntax, EAM.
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
[npts,n]=size(y);
if n~=size(rr,1)
  rr=rr(1)*eye(n,n);
end
%
%  Code for a new random number seed every time. 
%
%  Old code for random number seed generation.
%
% randn('seed',sum(100*clock));
%
%  Initialize the pseudo-random number stream.
%
%  Versions earlier than 2011a:
%
% if verLessThan('matlab','7.12')
%   s=RandStream.create('mt19937ar','seed',sum(100*clock));
%   RandStream.setDefaultStream(s);
% else
%
%  Versions 2011a and later:
%
%   s=RandStream('mt19937ar','Seed','shuffle');
%   RandStream.setGlobalStream(s);
% end
%
%  Add white Gaussian noise using the 
%  noise levels specified in the noise 
%  covariance matrix rr.  
%
nse=zeros(npts,n);
for j=1:n,
  nse(:,j)=sqrt(rr(j,j))*randn(npts,1);
end
z=y+nse;
return
