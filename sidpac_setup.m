%
%  SIDPAC_SETUP  Set up MATLAB path to include SIDPAC  
%
%  Usage: sidpac_setup;
%
%  Description:
%
%    Modifies the MATLAB search path to include SIDPAC software.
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
%      26 Oct 2016 - Created and debugged, EAM.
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
%  ParentDir is the directory containing SIDPAC.  
%
ParentDir='C:\Users\emorelli\Documents\SIDPAC';
path([ParentDir,'\SIDPAC_Demos\3D_Data_Visualization'],path),
path([ParentDir,'\SIDPAC_Demos'],path),
path([ParentDir,'\GUI_V2.0'],path),
path([ParentDir,'\F16_NLS_V2.0\Utilities'],path),
path([ParentDir,'\F16_NLS_V2.0'],path),
path([ParentDir],path),
clear ParentDir;
return
