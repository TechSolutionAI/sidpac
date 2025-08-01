function fds = fdata2fds(fdata)
%
%  FDATA2FDS  Converts from standard fdata matrix format to standard fds data structure format.  
%
%  Usage: fds = fdata2fds(fdata);
%
%  Description:
%
%    Stores the standard SIDPAC array (fdata) to the  
%    standard SIDPAC flight data structure (fds).
%
%  Input:
%    
%    fdata = flight data array in standard configuration.
%
%  Output:
%
%    fds = flight data structure in standard configuration.
%

%
%    Calls:
%      fds_init.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Apr 2004 - Created and debugged, EAM.
%      13 Nov 2007 - Changed dt calculation, EAM.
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
%  Initialize the data structure.
%
fds=fds_init;
%
%  Assign the data fields in fds.
%
%  The time vector t starts at zero and 
%  has constant sampling intervals.
%
t=fdata(:,1);
npts=length(t);
t=t-t(1);
dt=t(2)-t(1);
t=[0:dt:(npts-1)*dt]';
%
%  Store the fdata array 
%  and time vector in fds.
%
fds.fdata=fdata;
fds.t=t;
return
