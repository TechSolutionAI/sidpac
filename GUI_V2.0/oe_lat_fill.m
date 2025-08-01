%
%  OE_LAT_FILL  Fills in initial parameter values for lateral output-error.  
%
%  Calling GUI: oe_lat_setup_gui.m
%
%  Usage: oe_lat_fill;
%
%  Description:
%
%    Fills in initial parameter values for lateral
%    output-error parameter estimation.  
%
%  Input:
%    
%    coe = cell structure:
%          coe.p0     = vector of initial parameter values.
%          coe.ip     = index vector to select estimated parameters.
%          coe.ims    = index vector to select measured states.
%          coe.imo    = index vector to select model outputs.
%          coe.x0     = initial state vector.
%          coe.u0     = initial control vector.
%          coe.fdata  = standard array of measured flight data, 
%                       geometry, and mass/inertia properties.  
%          coe.plab   = labels for the parameters.
%          coe.runopt = dynamic model flag:
%                       = 1 for longitudinal dynamics
%                       = 2 for lateral dynamics
%          coe.dopt   = dimensional parameters flag:
%                       = 1 for nondimensional parameters 
%                       = 2 for dimensional parameters
%
%  Output:
%
%     Updated values in the lateral setup GUI for output-error.
%

%
%    Calls:
%      roundd.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      08 Aug 2006 - Created and debugged, EAM.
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
%  Lateral case. 
%
dopt=evalin('base','coe.dopt');
set(handles.dimension_popup,'Value',dopt);
p0=evalin('base','coe.p0');
ip=evalin('base','coe.ip');
ns=4;
nc=3;
no=5;
ndec=3;
%
%  A matrix.
%
for i=1:ns
  for j=1:ns
    eval(['set(handles.a',num2str(i),num2str(j),...
          '_edit,''Value'',p0(',num2str((i-1)*(ns+nc)+j),'));']);
    eval(['set(handles.a',num2str(i),num2str(j),...
          '_edit,''String'',num2str(roundd(p0(',num2str((i-1)*(ns+nc)+j),'),ndec)));']);
    eval(['set(handles.a',num2str(i),num2str(j),...
          '_switch,''Value'',ip(',num2str((i-1)*(ns+nc)+j),'));']);
  end
end
%
%  B matrix.
%
for i=1:ns
  for j=ns+1:ns+nc
    eval(['set(handles.b',num2str(i),num2str(j-ns),...
          '_edit,''Value'',p0(',num2str((i-1)*(ns+nc)+j),'));']);
    eval(['set(handles.b',num2str(i),num2str(j-ns),...
          '_edit,''String'',num2str(roundd(p0(',num2str((i-1)*(ns+nc)+j),'),ndec)));']);
    eval(['set(handles.b',num2str(i),num2str(j-ns),...
          '_switch,''Value'',ip(',num2str((i-1)*(ns+nc)+j),'));']);
  end
end
%
%  D matrix - bias terms only.
%
for i=1:no
  eval(['set(handles.d',num2str(i),num2str(nc),...
        '_edit,''Value'',p0(',num2str(ns*(ns+nc)+i),'));']);
  eval(['set(handles.d',num2str(i),num2str(nc),...
        '_edit,''String'',num2str(roundd(p0(',num2str(ns*(ns+nc)+i),'),ndec)));']);
  eval(['set(handles.d',num2str(i),num2str(nc),...
        '_switch,''Value'',ip(',num2str(ns*(ns+nc)+i),'));']);
end
imo=evalin('base','coe.imo');
set(handles.beta_output_switch,'Value',imo(1));
set(handles.p_output_switch,'Value',imo(2));
set(handles.r_output_switch,'Value',imo(3));
set(handles.phi_output_switch,'Value',imo(4));
set(handles.ay_output_switch,'Value',imo(5));
return
