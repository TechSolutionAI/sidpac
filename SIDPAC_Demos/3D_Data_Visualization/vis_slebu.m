%
%  VIS_SLEBU  Updates independent variable slider edit boxes.
%
%  Calling GUI: vis_gui
%
%  Usage: vis_slebu;
%
%  Description:
%
%    Updates independent variable slider edit boxes
%    according to user settings in the figure window.  
%
%  Input:
%
%    None
%
%  Output:
%
%    Updated slider edit boxes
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
%  Get the String from the edit box.  Note that 
%  the String and the Value can be different for an edit box.  
%  The String is being used exclusively to represent the
%  current numerical value in the edit box.  
%
slebval=str2num(get(hObject,'String'));
%
%  Keep the input value from the edit box within
%  the current slider limits.  
%
slebtag=get(hObject,'Tag');
slH=eval(['handles.',slebtag(1:3)]);
slebval=max(get(slH,'Min'),min(slebval,get(slH,'Max')));
%
%  Set the slider position to match the input edit box value.
%
set(slH,'Value',slebval);
%
%  Limit displayed value to 3 decimal places.  
%
set(hObject,'String',num2str(fix(slebval*1000)/1000));
return
