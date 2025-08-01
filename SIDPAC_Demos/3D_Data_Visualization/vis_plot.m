%
%  VIS_PLOT  Draws a 3D plot of selected parts of a database.
%
%  Calling GUI: vis_gui
%
%  Usage: vis_plot;
%
%  Description:
%
%    Draws a 3D plot of selected parts of a database 
%    according to user settings in the figure window.  
%
%  Input:
%
%    None
%
%  Output:
%
%    graphics:
%      3D plot
%
%

%
%    Calls:
%      ac_aero.m
%      comfun.m
%      plot3d.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      19 Sep 1999 - Created and debugged, EAM.
%      04 Feb 2001 - Updated to use fival, EAM.
%      11 Feb 2001 - Modified to separate modeling and visualization, EAM.
%      17 Mar 2001 - Added capability to visualize modeling results, EAM.
%      28 Apr 2001 - Repaired bug in plotting for independent variables not
%                    chosen in the same order as in the pop-up list, EAM.
%      03 May 2009 - Modified for GTM, EAM.  
%      31 May 2009 - Modified for generic aircraft use, EAM.
%      14 Feb 2010 - Modified for generic use, EAM.
%      11 Apr 2010 - Added capability to plot CX and CZ, EAM.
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
%  Return without plotting if the independent variables
%  are the same.  This is done to avoid errors in the 
%  data collection routines.  
%
dv=get(handles.dv_popup,'Value');
iv1=get(handles.iv1_popup,'Value');
iv2=get(handles.iv2_popup,'Value');
if iv1==iv2
  return
end
%
%  Set all labels to default values.
%
labmat=get(handles.iv1_popup,'String');
%
%  Read fixed independent variable values from the figure window.
%
nvar=length(labmat);
fval=zeros(nvar-2,1);
k=0;
for j=1:nvar,
  if j~=iv1 && j~=iv2,
    k=k+1;
    ebval=eval(['get(handles.edit',num2str(k),',''String'');']);
    eval(['fval(',num2str(j),')=',ebval,';']);
  end
end
%
%  Read custom limits from the figure window.
%
iv1div=10;
iv2div=10;
d1=(get(handles.s1H,'Value') - get(handles.s1L,'Value'))/iv1div;
d2=(get(handles.s2H,'Value') - get(handles.s2L,'Value'))/iv2div;
%
%  Get the number of controls.
%
c=evalin('base','c');
nc=length(c.uinit);
%
%  Acquire database values.
%
xp=zeros(iv1div*iv2div,2);
zp=zeros(iv1div*iv2div,1);
d2r=pi/180;
k=0;
for i=1:iv1div,
  for j=1:iv2div,
    k=k+1;
%
%  Set independent variable values.
%
    ivp=fval;
    ivp(iv1)=get(handles.s1L,'Value') + (i-1)*d1;
    xp(k,1)=ivp(iv1);
    ivp(iv2)=get(handles.s2L,'Value') + (j-1)*d2;
    xp(k,2)=ivp(iv2);
%
%  Compute aerodynamic coefficients.
%
    V=ivp(1);
    beta=ivp(2);
    alpha=ivp(3);
    p=ivp(4);
    q=ivp(5);
    r=ivp(6);
    mach=ivp(7);
    u=ivp(7+1:7+nc);
    [CX,CY,CZ,C1,Cm,Cn,CD,CL]=eval([c.ac,'_aero(V,alpha,beta,p*d2r,q*d2r,r*d2r,mach,u,c)']);
%
%  Assign the dependent variable for plotting.
%
    switch dv
      case 1,
        zp(k)=CX;
      case 2,
        zp(k)=CZ;
      case 3,
        zp(k)=Cm;
      case 4,
        zp(k)=CY;
      case 5,
        zp(k)=C1;
      case 6,
        zp(k)=Cn;
      case 7,
        zp(k)=CD;
      case 8,
        zp(k)=CL;
    end
  end
end
%
%  Set the axis labels.  
%
xlbl=labmat{iv1};
ylbl=labmat{iv2};
dvlabmat=get(handles.dv_popup,'String');
zlbl=dvlabmat{dv};
%
%  Plot flight data using blue markers.
%  Flight data markers must be plotted first, 
%  or else the scaling gets messed up inside 
%  MATLAB routine plot3.m.
%
if get(handles.flt_checkbox,'Value') && evalin('base','exist(''fds'',''var'') && exist(''fdata'',''var'')')
  fds=evalin('base','fds');
  fdata=evalin('base','fdata');
  piv1=find(strcmp(['  ',labmat{iv1},' '],fds.varlab));
  piv2=find(strcmp(['  ',labmat{iv2},' '],fds.varlab));
  pdv=find(strcmp(['  ',dvlabmat{dv},' '],fds.varlab));
  plot3(gca,fdata(:,piv1),fdata(:,piv2),fdata(:,pdv),'bo','MarkerSize',3,'LineWidth',1)
  hold on,
end
%
%  Draw the 3D plot.  Include the model surface, 
%  if the mdlplot flag is set greater than zero.  
%  Regressor matrix xp must be filled in with fixed 
%  values for the calculation of the model surface
%  values to plot.  
%
% if exist('mdlplot','var') & mdlplot > 0
% %
% %  Only plot the model surface if the model definition 
% %  is available for the selected dependent variable.  
% %
%   clear app iapp;
%   switch dv
%     case 1,
%       if exist('apL','var') & exist('iapL','var')
%         app=apL;
%         iapp=iapL;
%       end
%     case 2,
%       if exist('apD','var') & exist('iapD','var')
%         app=apD;
%         iapp=iapD;
%       end
%     case 3,
%       if exist('apm','var') & exist('iapm','var')
%         app=apm;
%         iapp=iapm;
%       end
%     case 4,
%       if exist('apY','var') & exist('iapY','var')
%         app=apY;
%         iapp=iapY;
%       end
%     case 5,
%       if exist('ap1','var') & exist('iap1','var')
%         app=ap1;
%         iapp=iap1;
%       end
%     case 6,
%       if exist('apn','var') & exist('iapn','var')
%         app=apn;
%         iapp=iapn;
%       end
%   end
% %
% %  Check for the model definition before plotting.
% %
%   if exist('app','var')
% %
% %  Assemble the regressor matrix for the model surface plot. 
% % 
%     ivar=find(nvec > 1);
%     nvar=length(ivar);
%     xtmp=zeros(size(zp,1),nvar);
%     for j=1:nvar,
%       if ivar(j)==iv1
%         xtmp(:,j)=xp(:,1);
%       elseif ivar(j)==iv2
%         xtmp(:,j)=xp(:,2);
%       else
%         xtmp(:,j)=fival(ivar(j))*ones(size(zp,1),1);
%       end
%     end
% %
% %  Center the independent variable data 
% %  and compute the model surface values.  
% %
%     xtmp=xtmp-ones(size(zp,1),1)*xftd0(ivar)';
%     yp=comfun(xtmp,app,iapp);
% %
% %  Draw the 3D plot.
% %
%     plot3d(xp,[zp,yp],xlbl,ylbl,zlbl);
%   end
% else
%
%  Plot data only, without identified model surface.
%
  plot3d(xp,zp,xlbl,ylbl,zlbl);
%
%  Re-position the z axis label, because the 
%  axis limits change when additional data are plotted.  
%
  xlim=get(gca,'XLim');
  ylim=get(gca,'YLim');
  zlim=get(gca,'ZLim');
  zlabel(zlbl,'Rotation',0,...
              'Position',[xlim(1)-(xlim(2)-xlim(1))/5,...
                          ylim(2)+(ylim(2)-ylim(1))/5,...
                          mean(zlim)]);
  hold off,
% end
%
%  Set size and position of the 3D plot.  The 
%  elements of the Position vector are 
%  [x offset, y offset, width, height].  
%  Position is defined relative to the lower 
%  left corner of the figure, with the upper right
%  corner coordinates defined as [1,1].  
%
% set(gca,'Position',[0.38 0.25 0.50 0.72]);
return
