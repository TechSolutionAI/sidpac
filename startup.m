%
%  STARTUP  Set-up for SIDPAC.  
%
%  Usage: startup;
%
%  Description:
%
%    Modifies the MATLAB search path to include 
%    SIDPAC software.  This script is automatically 
%    executed when MATLAB is started.
%
%  Input:
%
%    None
%
%  Output:
%
%    updated MATLAB path
%

%
%    Calls:
%      sid_plot_color.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      31 Oct 2005 - Created and debugged, EAM.
%      04 Nov 2005 - Modified for SIDPAC version 2.0, EAM.
%      26 Oct 2007 - Modified for SIDPAC version 3.0, EAM.
%      04 Jan 2010 - Added pseudo-random number stream initialization, EAM.
%      04 Dec 2012 - Added pseudo-random number stream initialization for MATLAB 2012b, EAM.
%      02 Jul 2015 - Updated pseudo-random number stream initialization, EAM.
%      13 Oct 2016 - Removed SIDPAC\Text_Examples directory, EAM.
%      13 Apr 2017 - Added call to sid_plot_color.m, EAM.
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
%  Morelli code.
%
%  ParentDir is the directory containing SIDPAC.  
%
% ParentDir='C:\My Documents\SIDPAC';
% path(path,[ParentDir]),
% path(path,[ParentDir,'\F16_NLS_V2.0']),
% path(path,[ParentDir,'\F16_NLS_V2.0\Utilities']),
% path(path,[ParentDir,'\GUI_V2.0']),
% path(path,[ParentDir,'\SIDPAC_Demos']),
% path(path,[ParentDir,'\SIDPAC_Demos\3D_Data_Visualization']),
% clear ParentDir;
%
%  Generic code.
%
% ParentDir=pwd;
% path(path,[ParentDir,'\SIDPAC_V3.0']),
% path(path,[ParentDir,'\SIDPAC_V3.0\F16_NLS_V2.0']),
% path(path,[ParentDir,'\SIDPAC_V3.0\F16_NLS_V2.0\Utilities']),
% path(path,[ParentDir,'\SIDPAC_V3.0\GUI_V2.0']),
% path(path,[ParentDir,'\SIDPAC_V3.0\SIDPAC_Demos']),
% path(path,[ParentDir,'\SIDPAC_V3.0\SIDPAC_Demos\3D_Data_Visualization']),
% clear ParentDir;
%
%  Initialize the pseudo-random number stream.
%
%  Versions earlier than 2011a:
%
if verLessThan('matlab','7.12')
  s=RandStream.create('mt19937ar','seed',sum(100*clock));
  RandStream.setDefaultStream(s);
else
%
%  Versions 2011a and later:
%
  s=RandStream('mt19937ar','Seed','shuffle');
  RandStream.setGlobalStream(s);
end
clear s;
%
%  Set default plot colors for versions 2014b and later.
%
sid_plot_color,
return
