function [xr,xlab,indx] = reggen(x,nord,maxord,lopt)
%
%  REGGEN  Generates all possible multivariate polynomial regressors, within specified order limits.  
%
%  Usage: [xr,xlab,indx] = reggen(x,nord,maxord,lopt);
%
%  Description:
%
%    Generates a set of regressors in matrix xr, using the 
%    explanatory variables in columns of x, with maximum explanatory 
%    variable orders in nord, and maximum order for each model term 
%    in maxord.  The output matrix xr does not include a constant 
%    regressor or the columns of x unless lopt is set to 1.  
%    Corresponding labels are assembled in rows of matrix xlab.  
%
%  Input:
%    
%         x = matrix of explanatory variable vectors.
%      nord = vector of maximum explanatory variable orders.
%    maxord = maximum order of each model term.
%      lopt = flag for including or excluding constant 
%             and linear terms (optional):
%               = 0 to exclude constant and linear terms (default)
%               = 1 to include constant and linear terms
%
%  Output:
%
%       xr = matrix of regressor column vectors.
%     xlab = matrix of regressor labels.
%     indx = indices of the generated regressors.
%

%
%    Calls:
%      rigen.m
%
%    Author:  Eugene A. Morelli
%
%    History:  
%      24 Jan 2000 - Created and debugged, EAM.
%      20 Sep 2002 - Added constant and linear regressors option, EAM.
%      24 Sep 2002 - Arranged generated regressors according 
%                    to ascending term order, EAM.
%      03 Jan 2010 - Modified to use rigen.m to generate function 
%                    indices consistent with nord and maxord, and
%                    corrected a bug that occurs when the number 
%                    of explanatory variables is large, EAM.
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
[npts,nvar]=size(x);
if nvar~=length(nord)
  error('Incorrect length for input vector nord');
end
if nargin < 4 || isempty(lopt)
  lopt=0;
end
maxord=min(maxord,sum(nord));
%
%  Generate all possible legal regressor indices.
%
[indx,nreg]=rigen(nord,maxord,lopt);
%
%  Now generate the regressors and the corresponding labels, 
%  based on the retained legal indices.
%
xr=zeros(npts,nreg);
xlab=char(zeros(nreg,23));
for i=1:nreg,
  xr(:,i)=ones(npts,1);
  tindx=indx(i);
  labstrt=0;
  if tindx==0
    tlab='constant';
  else
    for j=1:nvar,
      ji=round(rem(tindx,10));
      if ji~=0
        xr(:,i)=xr(:,i).*(x(:,j).^ji);
%
%  Compose the label for the first variable in the ith term.  
%
        if labstrt==0
          labstrt=1;
          if ji>1
            tlab=['X',num2str(j),'^',num2str(ji)];
          else
            tlab=['X',num2str(j)];
          end
        else
%
%  Compose the label for subsequent variables in the ith term.
%
          if ji>1
            tlab=[tlab,'*X',num2str(j),'^',num2str(ji)];
          else
            tlab=[tlab,'*X',num2str(j)];
          end
        end
      end
      tindx=floor(tindx/10);
    end
  end
%
%  Assign the label.
%
  nchar=length(tlab);
  xlab(i,[1:nchar])=tlab;
end
return
