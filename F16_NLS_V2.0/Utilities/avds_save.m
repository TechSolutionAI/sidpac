function x = avds_save(fdata)
%
%  AVDS_SAVE  Saves flight data in AVDS format for playback.
%
%  Usage: x = avds_save(fdata);
%
%  Description:
%
%    Assembles data matrix x for playback using the AVDS software, 
%    based on data in the fdata array in standard configuration.  
%    Output matrix x contains all the data needed for AVDS playback 
%    in the order expected by the playback.sim.ini file.  
%    An ASCII file named playback.dat is also output.  
%
%  Input:
%
%    fdata = flight test data array in standard configuration.
%
%  Output:
%
%        x = matrix of playback data in column vectors.
%
%        files:
%          playback.save.txt
%

%
%    Calls:
%      None
%
%    Author:  Eugene A. Morelli
%
%    History:
%      13 Jan 2015 - Created and debugged, EAM.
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
[npts,n]=size(fdata);
x=zeros(npts,21);
[fid,message]=fopen('playback.save.txt','w');
if fid < 3 
  message,
  return
end
t=fdata(:,1);
t=t-t(1);
d2r=pi/180;
kts2fps=1.68781;
craftmask=zeros(npts,1);
x=[t,fdata(:,32),fdata(:,31),-fdata(:,30),fdata(:,[8:10]), ...
   craftmask,8*ones(npts,1), ...
   255*fdata(:,36)/100,fdata(:,[4,3]),-fdata(:,13), ...
   fdata(:,2)/kts2fps,fdata(:,28), ...
   2*[-fdata(:,16),fdata(:,15),fdata(:,17)]*d2r,...
   2*[-fdata(:,15),fdata(:,18),fdata(:,14)]*d2r];
[npts,n]=size(x);
for i=1:npts,
  for j=1:n,
    if j==8
      fprintf(fid,' %x ',x(i,j));
    elseif j==10
      fprintf(fid,' %i ',x(i,j));
    else
      fprintf(fid,' %12.4e ',x(i,j));
    end
  end
  fprintf(fid,'\n');
end
fclose(fid);
return
