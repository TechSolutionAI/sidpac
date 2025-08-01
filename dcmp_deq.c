//
//  MEX function dcmp_deq.c
//
//  MEX file equivalent of dcmp_deq.m
//
//  Usage: xd = dcmp_deq(p,u,x,c);
//
//  Description:
//
//    Computes the state vector derivatives 
//    for data compatibility analysis.  
//
//  Input:
//    
//      p = vector of parameter values.
//      u = input vector = [ax,ay,az,p,q,r]'.
//      x = state vector = [u,v,w,phi,the,psi]'.
//      c = cell structure:
//          c.p0c   = vector of initial parameter values.
//          c.ipc   = index vector to select estimated parameters.
//          c.ims   = index vector to select measured states.
//          c.imo   = index vector to select model outputs.
//          c.x0    = initial state vector.
//          c.fdata = standard array of measured flight data, 
//                    geometry, and mass/inertia properties.  
//
//  Output:
//
//     xd = time derivative of the state vector.
//
//
//    Calls:
//      None
//
//    Author:  Eugene A. Morelli
//
//    History:  
//      10 Nov 2000 - Created and debugged, EAM.
//      07 Mar 2018 - Changed name from dcmp_eqs.c to dcmp_deq.c, EAM.
//
//  Copyright (C) Eugene A. Morelli
//
//  This software and/or technical data carry no warranty 
//  of any kind, either expressed, implied, or statutory. 
//
//  Please email bug reports or suggestions for improvements to:
//
//    e.a.morelli@nasa.gov
//

#include <math.h>
#include "mex.h"

/* Input Arguments */

#define	P_IN	prhs[0]
#define	U_IN	prhs[1]
#define	X_IN	prhs[2]
#define	C_IN	prhs[3]


/* Output Arguments */

#define	XD_OUT	plhs[0]

/* Define MAX and MIN functions */

#if !defined(MAX)
#define	MAX(A, B)	((A) > (B) ? (A) : (B))
#endif

#if !defined(MIN)
#define	MIN(A, B)	((A) < (B) ? (A) : (B))
#endif

#define G 32.174
#define D2R 3.14159265358979/180
#define MAX_NP 18
#define MAX_NS 6
#define MAX_NI 6
#define MAX_FDATA 90

static void dcmp_deq(double	xd[], 
                     double p[], double u[], double x[], 
                     double p0c[], double ipc[], double ims[], 
                     double x0[], double fdata[])
{
  const int XINDX[6]={ 73, 74, 75, 7, 8, 9};
  int i, j;
  double pc[MAX_NP], xl[MAX_NS];
  double ub, vb, wb, phi, the, psi;

//
//  Substitute measured states. 
//
//  Use a local copy of x, called xl, 
//  to avoid overwriting the input vector x.
//
  for (i=0;i<MAX_NS;i++) {
    xl[i] = x[i];
    if (ims[i]) {
      xl[i] = fdata[XINDX[i]];
      if ((XINDX[i]!= 73)&&(XINDX[i]!=74)&&(XINDX[i]!=75)) { 
  	    xl[i]=xl[i]*D2R;
      } 
    }
  }

// Initialize the parameters. 

  j=0;
  for (i=0;i<MAX_NP;i++) {
//  mexPrintf("\n Element %i of p0c is %f \n", i, p0c[i]);
    if (ipc[i]) {
      pc[i] = p[j];
      j++;
    } 
    else {
      pc[i] = p0c[i];
    } 
  }

//
//  Assign state variables.
//
  ub=xl[0];
  vb=xl[1];
  wb=xl[2];
  phi=xl[3];
  the=xl[4];
  psi=xl[5];
  
/* u equation. */ 
  xd[0] = (u[5]+pc[5])*vb - (u[4]+pc[4])*wb 
          - G*sin(the) + u[0] + pc[0];

/* v equation. */
  xd[1] = -(u[5]+pc[5])*ub + (u[3]+pc[3])*wb 
          + G*cos(the)*sin(phi) + u[1] + pc[1];

/* w equation. */
  xd[2] = (u[4]+pc[4])*ub - (u[3]+pc[3])*vb 
          + G*cos(the)*cos(phi) + u[2] + pc[2];

/* psi equation. */
  xd[5] = (sin(phi)*(u[4]+pc[4]) + cos(phi)*(u[5]+pc[5]))/cos(the);

/* phi equation. */
  xd[3] = (u[3]+pc[3]) + sin(the)*xd[5];

/* the equation. */
  xd[4] = cos(phi)*(u[4]+pc[4]) - sin(phi)*(u[5]+pc[5]); 

    return;
}

void mexFunction( int nlhs, mxArray *plhs[], 
            		  int nrhs, const mxArray *prhs[] )
     
{ 
  double *xd; 
  double *p, *u, *x; 
  mxArray *cell_ptr;
  double *p0c, *ipc, *ims, *x0;
  double fdata[MAX_FDATA];
  int ndim=2;
  int subs[2];
  int index, j;
  unsigned int m, n;
  int ns, np, ni; 
    
/* Check for proper number of arguments */
    
  if (nrhs != 4) { 
	  mexErrMsgTxt("Four input arguments required."); 
  } 
  else if (nlhs > 1) {
	  mexErrMsgTxt("Too many output arguments."); 
  } 
    
/*  Check the dimensions of x.  */
/*  Legal dimensions are (MAX_NS x 1) or (1 x MAX_NS). */

  m = mxGetM(X_IN); 
  n = mxGetN(X_IN);
  if (!mxIsDouble(X_IN) || mxIsComplex(X_IN) || 
	   (MAX(m,n) != MAX_NS) || (MIN(m,n) != 1)) { 
	  mexErrMsgTxt(" Input x must be a properly sized real vector."); 
  } 
  ns = MAX(m,n);
    
/* Create a matrix for the return argument */ 
  XD_OUT = mxCreateDoubleMatrix(ns, 1, mxREAL); 
    
/*  Check the dimensions of p.  */
  m = mxGetM(P_IN); 
  n = mxGetN(P_IN);
  if (!mxIsDouble(P_IN) || mxIsComplex(X_IN) || 
	   (MAX(m,n) > MAX_NP) || (MIN(m,n) != 1)) { 
	  mexErrMsgTxt(" Input p must be a real vector."); 
  } 
  np = MAX(m,n);

/*  Check the dimensions of u.  */
/*  Input u includes fdata.  */
  m = mxGetM(U_IN); 
  n = mxGetN(U_IN);
  if (!mxIsDouble(U_IN) || mxIsComplex(U_IN) || 
	   (MAX(m,n) > MAX_NI+MAX_FDATA) || (MIN(m,n) != 1)) { 
	  mexErrMsgTxt(" Input u must be a real vector."); 
  } 
  ni = MAX(m,n)-MAX_FDATA;

/* Assign pointers to the various parameters */ 
  xd = mxGetPr(XD_OUT);
    
  p = mxGetPr(P_IN); 
  u = mxGetPr(U_IN); 
  x = mxGetPr(X_IN);

/* Access the elements of the cell structure */

/*  p0c  */
  subs[0]=0;
  subs[1]=0;
  index = mxCalcSingleSubscript(C_IN, ndim, subs);
  cell_ptr = mxGetCell(C_IN, index);
  p0c = mxGetPr(cell_ptr);

/*  ipc  */
  subs[0]=1;
  subs[1]=0;
  index = mxCalcSingleSubscript(C_IN, ndim, subs);
  cell_ptr = mxGetCell(C_IN, index);
  ipc = mxGetPr(cell_ptr);

/*  ims  */
  subs[0]=2;
  subs[1]=0;
  index = mxCalcSingleSubscript(C_IN, ndim, subs);
  cell_ptr = mxGetCell(C_IN, index);
  ims = mxGetPr(cell_ptr);

/*  skip imo  */
  
/*  x0  */
  subs[0]=4;
  subs[1]=0;
  index = mxCalcSingleSubscript(C_IN, ndim, subs);
  cell_ptr = mxGetCell(C_IN, index);
  x0 = mxGetPr(cell_ptr);
        
//  Skip the fdata contained in c, because fdata was appended  
//  to u to accommodate the numerical integration.  
        
/*  fdata has been appended to u.  */
  for (j=ni;j<ni+MAX_FDATA;j++) {
    fdata[j-ni] = u[j];
  }
        
/* Do the actual computations in a subroutine */
  dcmp_deq(xd,p,u,x,p0c,ipc,ims,x0,fdata); 
    
  return;
}
