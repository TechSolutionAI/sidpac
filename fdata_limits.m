function fdlim = fdata_limits(fdata,fdindx)
%
%  Finds maximum and minimum values of fdata variables.
%
%  Usage: fdlim = fdata_limit(fdata,fdindx);
%
%  Description:
%
%    Finds maximum and minimum values for 
%    selected data from the standard fdata array.  
%
%  Input:
%
%    fdata = flight data in standard configuration.
%   fdindx = vector of indices specifying the column(s) of fdata.
%
%  Output:
%
%    fdlim = matrix of minimum and maximum values: 
%           [min(fdata(:,fdindx)),max(fdata(:,fdindx))];
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      27 Nov 2012 - Created and debugged, EAM.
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

%
%  Initialization.
%
fdindx=cvec(fdindx)';
fdlim=zeros(2,length(fdindx));
fdlim(1,:)=min(fdata(:,fdindx));
fdlim(2,:)=max(fdata(:,fdindx));
return
