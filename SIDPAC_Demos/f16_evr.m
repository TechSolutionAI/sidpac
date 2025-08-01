function evr = f16_evr(fds,auto,evr)
%
%  F16_EVR  Generates explanatory variable ranges from F-16 flight data.
%
%  Usage: evr = f16_evr(fds,auto,evr);
%
%  Description:
%
%    Generates explanatory variable ranges from flight data 
%    for use in acquiring data from the simulation database 
%    for local response surface modeling.  Output evr contains
%    explanatory variable ranges, step sizes, number of points to be 
%    collected, and default fixed value, in sub-fields for 
%    each explanatory variable field in the data structure evr.  
%    If input evr is omitted, the values for output evr
%    are computed from fdata.  Optional input auto 
%    allows interactive specification of the explanatory variable
%    ranges and the number of data points in each range.  
%
%  Input:
%
%      fds = flight data structure in standard configuration.
%     auto = flag indicating type of operation (optional):
%            = 1 for automatic  (no user input required).
%            = 0 for manual  (user input required, default).
%      evr = overrides evr computed from fdata  (optional).
%
%  Output:
%
%    evr = data structure defining explanatory variable ranges and data:
%            .vt    = airspeed, ft/s.
%            .beta  = sideslip angle, deg.
%            .alpha = angle of attack, deg.
%            .p     = roll rate, deg/s.
%            .q     = pitch rate, deg/s.
%            .r     = yaw rate, deg/s.
%            .mach  = mach number.
%            .thtl  = throttle position, fraction of full throttle.
%            .stab  = stabilator deflection, deg.
%            .ail   = aileron deflection, deg.
%            .rdr   = rudder deflection, deg.
%              .n    = number of points in the range for the parent variable.
%              .lim  = range limits for the parent variable = [xmin, xmax].
%              .del  = step size over the range for the parent variable.  
%              .fval = fixed value of the parent variable for plotting or data collection (default = mean value).
%
%

%
%    Calls:
%      cvec.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      29 Aug 1999 - Created and debugged, EAM.
%      15 Jan 2001 - Combined lon and lat/dir explanatory variables, EAM.
%      27 Jan 2001 - Implemented overrides and upgraded printed output, EAM.
%      04 Feb 2001 - Implemented manual and automatic modes, EAM.
%      30 Jan 2010 - Modified evr to a data structure, removed unnecessary input and outputs, EAM.
%      14 Feb 2010 - Added thtl input, EAM.
%      21 Sep 2017 - Changed name from gen_ivr.m to f16_evr.m, EAM.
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
%  Set operational mode.
%
if nargin < 2 || isempty(auto)
  auto=0;
end
%
%  Assemble the default evr data structure, if necessary.
%
if nargin < 3 || isempty(evr)
  evr=struct('vt',[],...
             'beta',[],...
             'alpha',[],...
             'p',[],...
             'q',[],...
             'r',[],...
             'mach',[],...
             'thtl',[],...
             'stab',[],...
             'ail',[],...
             'rdr',[]);
  fnames=fieldnames(evr);
  nvar=length(fnames);
  for j=1:nvar,
    evr.(fnames{j}).n=4;
  end
%
%  Assume approximately constant airspeed, mach number, and throttle position.
%
  evr.vt.n=1;
  evr.mach.n=1;
  evr.thtl.n=1;
%
%  Number of values for each explanatory variable
%  must be a positive integer.  Find the indices for
%  the explanatory variables by matching variable labels.
%
  indx=ones(nvar,1);
  for j=1:nvar,
    evr.(fnames{j}).n=round(max(1,evr.(fnames{j}).n));
    indx(j)=find(strcmp(['  ',fnames{j},' '],fds.varlab));
  end
%
%  Independent variable limits based on fdata, 
%  unless evr is input.
%
  fdata=fds.fdata;
  for j=1:nvar,
    evr.(fnames{j}).lim=[min(fdata(:,indx(j))),max(fdata(:,indx(j)))];
    if evr.(fnames{j}).n > 1
      evr.(fnames{j}).del=(max(fdata(:,indx(j))) - min(fdata(:,indx(j))))/(evr.(fnames{j}).n-1);
    else
      evr.(fnames{j}).del=evr.(fnames{j}).lim(2)-evr.(fnames{j}).lim(1);
    end
  end
else
  fnames=fieldnames(evr);
  nvar=length(fnames);
%
%  Number of values for each explanatory variable
%  must be a positive integer.  Find the indices for
%  the explanatory variables by matching variable labels.
%
  indx=ones(nvar,1);
  for j=1:nvar,
    evr.(fnames{j}).n=round(max(1,evr.(fnames{j}).n));
    indx(j)=find(strcmp(['  ',fnames{j},' '],fds.varlab));
  end
end
%
%  Correct any improper explanatory variable range limits.
%
for j=1:nvar,
  if evr.(fnames{j}).lim(2) <= evr.(fnames{j}).lim(1)
    evr.(fnames{j}).lim(2)=evr.(fnames{j}).lim(1);
    evr.(fnames{j}).n=1;
    evr.(fnames{j}).del=1;
  end
end
%
%
%  Automatic mode.
%
%
if auto > 0
%
%  Print out the explanatory variable ranges.
%
  fprintf('\n\nExplanatory Variables:\n')
  fprintf('\n   No.   Variable           Low          High       Range      Step     Points\n')
  fprintf('   ---   --------           ---          ----       -----      ----     ------')
  npts=1;
  for j=1:nvar,
    fprintf('\n   %2i    %8s     %10.3f    %10.3f    %7.3f    %7.3f     %3i',...
            j,char(fds.varlab(indx(j))),evr.(fnames{j}).lim(1),evr.(fnames{j}).lim(2),...
            evr.(fnames{j}).lim(2)-evr.(fnames{j}).lim(1),...
            evr.(fnames{j}).del,evr.(fnames{j}).n),
    npts=npts*evr.(fnames{j}).n;
  end
  fprintf('\n\n Number of data points = %i\n\n',npts)
else
%
%
%  Manual mode.
%
%
%  Allow overrides for manual operation mode.
%
  no=1;
  while no > 0
%
%  Print out the explanatory variable ranges.
%
    fprintf('\n\nIndependent Variables:\n')
    fprintf('\n   No.   Variable           Low          High       Range      Step     Points\n')
    fprintf('   ---   --------           ---          ----       -----      ----     ------')
    npts=1;
    for j=1:nvar,
      fprintf('\n   %2i    %8s     %10.3f    %10.3f    %7.3f    %7.3f     %3i',...
              j,char(fds.varlab(indx(j))),evr.(fnames{j}).lim(1),evr.(fnames{j}).lim(2),...
              evr.(fnames{j}).lim(2)-evr.(fnames{j}).lim(1),...
              evr.(fnames{j}).del,evr.(fnames{j}).n),
      npts=npts*evr.(fnames{j}).n;
    end
    fprintf('\n\n Number of data points = %i\n\n',npts)
% 
%  Ask analyst for override.
%
    no=input('\n Enter the explanatory variable number for range override (0 to quit) ');
    no=max(0,min(round(no),nvar));
    if no > 0
      fprintf('\n\n For explanatory variable %2i :\n',no);
%
%  Lower limit override.
%
      llim=input('\n Enter the new lower limit (return to skip): ');
      if ~isempty(llim)
        evr.(fnames{no}).lim(1)=llim;
      end
%
%  Upper limit override.
%
      ulim=input('\n Enter the new upper limit (return to skip): ');
      if ~isempty(ulim)
        if ulim > evr.(fnames{no}).lim(1)
          evr.(fnames{no}).lim(2)=ulim;
        end
      end
%
%  Number of values override.
%
      nval=input('\n Enter the new number of values (return to skip): ');
      if ~isempty(nval)
        nval=max(1,round(nval));
        if nval > 1
          evr.(fnames{no}).del=(evr.(fnames{no}).lim(2)-evr.(fnames{no}).lim(1))/(nval-1);
        else
          evr.(fnames{no}).del=evr.(fnames{no}).lim(2)-evr.(fnames{no}).lim(1);
        end
        evr.(fnames{no}).n=nval;
      end
%
%  Correct any improper explanatory variable range limits.
%
      if evr.(fnames{no}).lim(2)<=evr.(fnames{no}).lim(1);
        evr.(fnames{no}).lim(2)=evr.(fnames{no}).lim(1);
        evr.(fnames{no}).n=1;
        evr.(fnames{no}).del=1;
      end
%
%  Sub-field .del must always be positive.
%
      if evr.(fnames{no}).del<=0
        evr.(fnames{no}).del=1;
      end
    end
  end
end
%
%  Compute the default values for the fixed 
%  explanatory variables. 
%
for j=1:nvar,
  evr.(fnames{j}).fval=mean(fds.fdata(:,indx(j)));
end
return
