%
%  DCMP_DEMO  Demonstrates data compatibility analysis using a SIDPAC GUI.  
%
%  Usage: dcmp_demo;
%
%  Description:
%
%    Demonstrates data compatibility analysis 
%    using flight test data from the NASA
%    F-18 High Alpha Research Vehicle (HARV) and 
%    the SIDPAC GUI for data compatibility.  
%
%  Input:
%
%    None
%
%  Output:
%
%    2D plots
%    data compatibility GUI
%

%
%    Calls:
%      harv2sid.m
%      dcmp_gui.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      29 Oct 2000 - Created and debugged, EAM.
%      01 Jan 2006 - Updated the code, EAM.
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
%  Load the flight test data.
%
load 'dcmp_demo_data.mat';
whos
%
%  Convert the data to standard format.
%
[fdata,fds]=harv2sid(fdata_153b);
%
%  Start the data compatibility GUI.
%
dcmp_gui
fprintf('\n\n End of demonstration \n\n')
return
