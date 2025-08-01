function [up,un] = input_split(u)
%
%  INPUT_SPLIT  Splits input u into positive and negative parts.  
%
%  Usage: [up,un] = input_split(u);
%
%  Description:
%
%    Splits the input u into equal length vectors with only positive (up)
%    and only negative (un) parts.  This is used to design inputs 
%    for controls that move in only one direction (one polarity).  
%
%  Input:
%    
%    u = input vector or matrix.
%
%  Output:
%
%    up = positive parts of the input vector or matrix.
%    un = negative parts of the input vector or matrix.
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      22 Apr 2014 - Created and debugged, EAM.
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
[npts,m]=size(u);
up=u;
un=u;
for j=1:m,
  pindx=find(u(:,j)>=0);
  nindx=find(u(:,j)<0);
  up(nindx,j)=zeros(length(nindx),1);
  un(pindx,j)=zeros(length(pindx),1);
end
return
