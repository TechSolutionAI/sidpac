%
%  VIS_SLU  Updates independent variable sliders.
%
%  Calling GUI: vis_gui
%
%  Usage: vis_slu;
%
%  Description:
%
%    Updates independent vaariable sliders 
%    according to user settings in the figure window.  
%
%  Input:
%
%    None
%
%  Output:
%
%    Updated sliders
%
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      31 May  2009 - Created and debugged, EAM.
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
%  Update slider that has been moved.
%
slval=get(hObject,'Value');
%
%  Limit displayed value to 4 decimal places.  
%
sltag=get(hObject,'Tag');
set(eval(['handles.',sltag,'_edit']),'String',num2str(fix(slval*10000)/10000));
return
