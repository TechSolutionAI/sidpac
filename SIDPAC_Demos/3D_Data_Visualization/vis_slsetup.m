%
%  VIS_SLSETUP  Sets up independent variable sliders.
%
%  Calling GUI: vis_gui
%
%  Usage: vis_slsetup;
%
%  Description:
%
%    Sets up independent variable sliders for drawing
%    a 3-D plot of selected parts of a database 
%    according to user settings in the figure window.  
%
%  Input:
%
%    None
%
%  Output:
%
%    Independent variable slider display  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      31 May 2009 - Created and debugged, EAM.
%      14 Feb 2010 - Modified for generic use, EAM.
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
%  Get independent variable labels.
%
evr=evalin('base','evr;');
labmat=fieldnames(evr);
nvar=length(labmat);
%
%  Set independent variable popup labels.  
%
set(handles.iv1_popup,'String',labmat);
set(handles.iv2_popup,'String',labmat);
%
%  Fixed independent variable text and edit boxes.  
%
iv1=get(handles.iv1_popup,'Value');
iv2=get(handles.iv2_popup,'Value');
%
%  Slider set-up for independent variable 1.  
%
%  Lower limit.
%
set(handles.s1L,'Min',eval(['evr.',labmat{iv1},'.lim(1);']));
set(handles.s1L,'Max',eval(['evr.',labmat{iv1},'.lim(2);']));
set(handles.s1L,'Value',eval(['evr.',labmat{iv1},'.lim(1);']));
%
%  Limit displayed value to 4 decimal places.  
%
set(handles.s1L_edit,'String',num2str(fix(get(handles.s1L,'Value')*10000)/10000));
%
%  Upper limit.
%
set(handles.s1H,'Min',eval(['evr.',labmat{iv1},'.lim(1);']));
set(handles.s1H,'Max',eval(['evr.',labmat{iv1},'.lim(2);']));
set(handles.s1H,'Value',eval(['evr.',labmat{iv1},'.lim(2);']));
%
%  Limit displayed value to 4 decimal places.  
%
set(handles.s1H_edit,'String',num2str(fix(get(handles.s1H,'Value')*10000)/10000));
%
%  Reset the fixed text.
%
set(handles.iv1_text,'String',[' < ',labmat{iv1},' < ']);
%
%  Slider set-up for independent variable 2.  
%
%  Lower limit.
%
set(handles.s2L,'Min',eval(['evr.',labmat{iv2},'.lim(1);']));
set(handles.s2L,'Max',eval(['evr.',labmat{iv2},'.lim(2);']));
set(handles.s2L,'Value',eval(['evr.',labmat{iv2},'.lim(1);']));
%
%  Limit displayed value to 4 decimal places.  
%
set(handles.s2L_edit,'String',num2str(fix(get(handles.s2L,'Value')*10000)/10000));
%
%  Upper limit.
%
set(handles.s2H,'Min',eval(['evr.',labmat{iv2},'.lim(1);']));
set(handles.s2H,'Max',eval(['evr.',labmat{iv2},'.lim(2);']));
set(handles.s2H,'Value',eval(['evr.',labmat{iv2},'.lim(2);']));
%
%  Limit displayed value to 4 decimal places.  
%
set(handles.s2H_edit,'String',num2str(fix(get(handles.s2H,'Value')*10000)/10000));
%
%  Reset the fixed text.
%
set(handles.iv2_text,'String',[' < ',labmat{iv2},' < ']);
return
