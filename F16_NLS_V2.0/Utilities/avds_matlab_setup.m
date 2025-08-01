%
%  AVDS_MATLAB_SETUP  Adds AVDS-to-MATLAB toolbox files to the MATLAB path.  
%
%  Usage: avds_matlab_setup;
%
%  Description:
%
%    Modifies the path to include the toolbox 
%    for data exchange between AVDS and MATLAB.  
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
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      26 Sep 2003 - Created and debugged, EAM.
%      14 May 2011 - Modified path for Windows 7, EAM.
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
ToolboxPath='C:\Program Files (x86)\AVDS\Utilities\MATLABToolbox\Toolbox';
ToolboxHelpPath=strcat(ToolboxPath,'\Help');
addpath(ToolboxHelpPath);
addpath(ToolboxPath);
clear ToolboxHelpPath ToolboxPath;
savepath;
return
