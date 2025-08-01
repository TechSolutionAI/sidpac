%
%  VIS_EBSETUP  Sets up fixed independent variable edit boxes. 
%
%  Calling GUI: vis_gui
%
%  Usage: vis_ebsetup;
%
%  Description:
%
%    Sets up fixed independent variable edit boxes
%    according to user settings in the figure window.  
%
%  Input:
%
%    None
%
%  Output:
%
%    Fixed independent variable display  
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      25 Sep 1999 - Created and debugged, EAM.
%      31 May 2009 - Modified for GTM, EAM.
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
%  Fill in fixed independent variable static text and fixed value edit boxes.  
%
iv1=get(handles.iv1_popup,'Value');
iv2=get(handles.iv2_popup,'Value');
k=0;
for j=1:nvar,
  if j~=iv1 && j~=iv2,
    k=k+1;
    set(eval(['handles.ftext',num2str(k)]),'String',labmat{j});
    set(eval(['handles.edit',num2str(k)]),'String',num2str(eval(['evr.',labmat{j},'.fval'])));
  end
end
return
