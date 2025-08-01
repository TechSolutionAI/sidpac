% SIDPAC Tools
%
% Air Data
%   airspeed       - Computes true airspeed using properties of the 1976 standard atmosphere.  
%   atm            - Computes air data using properties of the 1976 standard atmosphere.  
%
% Data Analysis
%   cmpsigs        - Compares signals, excluding biases and scaling.
%   compfc         - Computes non-dimensional force coefficients.
%   compfmc        - Computes non-dimensional force and moment coefficients.  
%   compmc         - Computes non-dimensional moment coefficients.
%   compmcrp       - Computes non-dimensional moment coefficients about a specified reference point.
%   compsnr        - Estimate signal-to-noise ratio using optimal global Fourier smoothing. 
%   compzs         - Constructs smoothed time series from Fourier sine series coefficients and the Wiener filter.  
%   compzsd        - Computes smoothed numerical time derivatives using Fourier analysis and the Wiener filter. 
%   cutftd         - Plots flight test data and implements manual data cutting for flight test maneuvers.  
%   damps          - Computes and displays modal damping and natural frequencies.
%   dband          - Applies a dead band to a time series.  
%   estlag         - Estimates pure time delay between two time series.
%   fftsinser      - Computes Fourier sine series coefficients using the FFT.  
%   fsinser        - Computes Fourier sine series coefficients.  
%   hsmoo          - Implements low-pass filtering using fixed-weight smoothing.  
%   integ          - Finds the time integral of a time series.  
%   intsinc        - Interpolates band-limited time series data, using the sampling theorem.  
%   lsmoo          - Smoothes noisy measured data using a local smoother.  
%   mfilts         - Gets the manually-selected cutoff frequencies.  
%   phasor         - Computes magnitude and phase angle of complex numbers.  
%   pwrband        - Finds the frequency band containing a given fraction of the power in a time series.  
%   rms            - Computes the root-mean-square value of the elements of a vector.  
%   smoo           - Optimal global Fourier smoothing. 
%   tshift         - Estimate relative time shift between two time series, using time-domain cross correlation.  
%   wnfilt         - Identifies signal and noise models for the optimal Wiener filter. 
%   xcorrs         - Cross-correlation estimate for time series.
%
% Data Compatibility Analysis
%   ab_deq         - Implements linearized wind-axis kinematic differential equations.  
%   ab_recon       - Computes reconstructed air flow angle data.
%   airchk         - Computes reconstructed air data for data compatibility analysis.
%   air_deq        - Implements kinematic differential equations for translational motion.  
%   dcmp           - Computes reconstructed outputs for data compatibility analysis.
%   dcmp_deq       - Implements aircraft kinematic equations for data compatibility analysis.  
%   dcmp_psel      - Implements settings in dcmp.m for data compatibility analysis.  
%   rotchk         - Computes reconstructed Euler angles for data compatibiliy analysis.
%   roteom         - Implements kinematic equations for rotational motion.  
%
% Equation Error
%   compreg        - Computes regressors of ordinary polynomial functions.  
%   confin         - Computes 95 percent confidence intervals for linear regression model outputs.
%   corrcoefs      - Calculates the correlation coefficient matrix.
%   correl         - Computes the estimated parameter correlation matrix.  
%   corx           - Computes the normalized regressor correlation matrix.  
%   dimx           - Dimensionalizes normalized variables.  
%   fmf            - Generates the nth-order Fourier modulating function for time vector t.
%   fmfmod         - Generates the ith-order derivative modulation of x using nth-order Fourier modulating functions.
%   gsdcompose     - Decomposes Gram-Schmidt orthogonal functions into original functions.  
%   gsorth         - Generates orthogonal functions using Gram-Schmidt orthogonalization.  
%   lesq           - Least squares linear regression.  
%   mfest          - Transfer function parameter estimation using Fourier modulating functions. 
%   model_eval     - Makes plots and computes diagnostics for evaluating linear regression models.  
%   model_results  - Exports linear regression modeling results to a file.
%   mof            - Identifies multivariate polynomial models from measured data using orthogonal functions.  
%   mordchk        - Makes model term order checks.  
%   nordchk        - Makes multiple explanatory variable order checks. 
%   normx          - Normalizes independent variables.  
%   offit          - Identifies multivariate polynomial models from measured data using orthogonal functions.  
%   ordchk         - Makes independent variable order checks in offit.m and mof.m.  
%   pfstat         - Computes the partial F statistic for hypothesis testing in model structure determination.  
%   polygen        - Generates specified multivariate polynomials.  
%   press          - Computes predicted sum of squares metric.  
%   r_colores      - Parameter covariance for colored residuals from linear regression.
%   r2             - Computes the coefficient of determination metric.  
%   regchk         - Check model regressors for correlation and signal-to-noise ratio.  
%   regcor         - Computes and displays pairwise regressor correlations.  
%   reggen         - Generates all possible multivariate polynomial regressors, within specified order limits.  
%   regmclin       - Computes regressor multiple collinearity diagnostics.  
%   regsel         - Removes a selected regressor from a regressor matrix.  
%   repchk         - Makes checks in offit.m and mof.m to avoid repeated orthogonal functions.  
%   rigen          - Generates all possible multivariate polynomial regressor indices, within specified order limits.  
%   splgen         - Generates spline functions.  
%   ssest          - Identifies linear state-space dynamics using equation-error parameter estimation.
%   stk_data       - Arranges wind tunnel data for least squares linear regression.  
%   swr            - Stepwise regression.
%   thiel          - Computes the Thiel inequality coefficient.
%   unstk_data     - Arranges wind tunnel data for 3D plotting.  
%   x_values       - Finds the distinct values in each column of a data matrix.  
%
% Experiment Design
%   dox            - Generates experiment designs for response surface modeling.  
%   input_split    - Splits input u into positive and negative parts.  
%   mkfswp         - Creates linear or log frequency sweep inputs.
%   mkmcos         - Creates multiple component sinusoidal inputs using cosine functions.  
%   mkmsin         - Creates multiple component sinusoidal inputs using sine functions.  
%   mkmsswp        - Creates orthogonal multi-sine inputs with minimized relative peak factor.
%   msswp_psd      - Analytically computes and plots the power spectra of multisine sweeps.  
%   mkrdm          - Creates random white or colored noise inputs.
%   mkrdmss        - Creates inputs using a sum of sine functions with random amplitudes and frequencies.  
%   mksqw          - Creates multi-step square wave inputs.  
%   mksswp         - Creates Schroeder sweep inputs with flat power spectra.  
%   peakfactor     - Computes the relative peak factor of a time series.  
%   pf_cost        - Computes the cost for peak factor minimization of multi-sine inputs.  
%   sqw_psd        - Analytically computes and plots the power spectra of square waves.  
%   sqw_tap        - Finds square wave time-amplitude points.  
%
% Frequency Domain
%   chirpz         - Chirp z-transform, computed using the definition. 
%   cmpbode        - Compares Bode plots for general transfer function models. 
%   cspect         - Computes cross spectral density estimates for measured time series.  
%   cspectc        - Computes cross spectral density estimates for measured time series.  
%   czts           - Chirp z-transform.  
%   dft            - Computes the discrete Fourier transform using the definition (i.e., no FFT).
%   estsvv         - Computes an estimate of the measurement noise spectral density matrix.  
%   fdoe           - Output-error parameter estimation in the frequency domain.
%   ficor          - Computes high-accuracy corrections for the finite Fourier integral.  
%   fint           - High-accuracy finite Fourier integral for arbitrary frequencies.
%   fintd          - High-accuracy finite Fourier integral of a time derivative for arbitrary frequencies.
%   fresp          - Computes the frequency response from measured input-output time series.  
%   frespc         - Computes the frequency response from measured input-output time series.  
%   loest          - Computes parameter estimates in a low-order equivalent system model structure. 
%   spect          - Computes auto spectral density estimates for measured time series.  
%   spectc         - Computes auto spectral density estimates for measured time series.  
%   tau_cost       - Computes the equation-error cost for estimating equivalent time delay.  
%   tfest          - Transfer function parameter estimation using equation-error in the frequency domain.
%   tfregr         - Assembles data for transfer function modeling using equation-error in the frequency domain.  
%
% Modeling
%   cmpdyn         - Compares identified linear dynamics to linearized simulation.
%   comfun         - Computes the value of a multivariate polynomial function.  
%   comfund        - Computes the partial derivative of a multivariate polynomial function.  
%   compcss        - Assembles constants for dimensional state-space models.  
%   flatss         - Frequency-domain lateral state-space model.  
%   flatss_roll    - Frequency-domain lateral state-space roll mode model.  
%   flattf         - Frequency-domain lateral transfer function model.  
%   flonss         - Frequency-domain longitudinal state-space model.  
%   flontf         - Frequency-domain longitudinal transfer function model.  
%   fnlatss        - Frequency-domain lateral state-space model using nondimensional parameters.  
%   fnlonss        - Frequency-domain longitudinal state-space model using nondimensional parameters.  
%   ftf            - Frequency-domain transfer function model.  
%   ftskew         - Frequency-domain time skew model. 
%   lnze           - Generates local linear dynamic system models using finite differences.  
%   massprop       - Assembles aircraft mass and moment of inertia data.  
%   ndscd          - Computes non-dimensional stability and control derivatives from linear dynamic system state space matrices.
%   nldyn          - Solves the nonlinear aircraft equations of motion for output-error parameter estimation.  
%   nldyn_deq      - Implements nonlinear aircraft equations of motion for output-error parameter estimation.  
%   ocf            - Converts a transfer function model to a state-space model in observer canonical form.  
%   ptrans         - Translates parameters for longitudinal LOES models.
%   ratelim        - Implements rate limits.  
%   scf            - Converts a transfer function model to state-space model canonical form.  
%   tlatss         - Time-domain lateral state-space model.  
%   tlatss_roll    - Time-domain lateral state-space roll mode model.  
%   tlatsssl       - Simulink equivalent of tlatss.m.
%   tlattf         - Time-domain lateral transfer function model.  
%   tlonss         - Time-domain longitudinal state-space model.  
%   tlonsssl       - Simulink equivalent of tlonss.m.
%   tlontf         - Time-domain longitudinal transfer function model.  
%   tnlatss        - Time-domain lateral state-space model using non-dimensional parameters.  
%   tnlonss        - Time-domain longitudinal state-space model using non-dimensional parameters.  
%   ttf            - Time-domain transfer function model.  
%
% Noise
%   buzz           - Adds white noise to time series.
%   buzzrr         - Adds white noise to time series.
%   colnse         - Generates colored noise.  
%   mkturb         - Generates turbulence time series using the Dryden spectrum.
%   model_err      - Displays noise level bounds.  
%   rrest          - Computes a noise covariance matrix estimate based on smoothed time series.
%   sensor_errors  - Adds random sensor errors to simulation outputs.
%
% Numerical Integration
%   ab3            - Numerical integration using 3rd order Adams-Bashforth.
%   adamb3         - Version of ab3.m used for parameter estimation.
%   adamb3a        - Version of ab3.m used for parameter estimation, with acceleration outputs.
%   rk2            - Second-order Runge-Kutta numerical integration.  
%   rk4            - Fourth-order Runge-Kutta numerical integration.  
%   runk2          - Second-order Runge-Kutta numerical integration used for parameter estimation.  
%   runk2a         - Version of runk2.m with acceleration outputs.
%   runk4          - Fourth-order Runge-Kutta numerical integration used for parameter estimation.  
%   runk4a         - Version of runk4.m with acceleration outputs.
%
% Optimization
%   cnvrg          - Checks convergence criteria.  
%   gold           - Finds the minimum of a function using a golden section search.  
%   grad           - Finds the gradient of a vector function using finite differences.  
%   simplex        - Simplex method for parameter optimization without cost gradients.  
%   solves         - Solves a set of nonlinear algebraic equations using modified Newton-Raphson.  
%
% Output Error
%   colores        - Calculates parameter covariance for colored residuals from output-error.
%   compcost       - Computes the output-error cost function.  
%   compcrb        - Computes Cramér-Rao bounds and the information matrix.  
%   estrr          - Computes an estimate of the noise covariance matrix.  
%   m_colores      - Vectorized version of colores.m.
%   mnr            - Computes the cost gradient and information matrix for parameter optimization.  
%   nldyn_psel     - Implements settings in nldyn.m for output-error parameter estimation.  
%   oe             - Output-error parameter estimation in the time domain.  
%   senchk         - Checks output sensitivities for correlation.  
%   senest         - Computes sensitivity estimates using finite differences.  
%   sens_cor       - Applies instrumentation error corrections to measured data.  
%
% Plotting
%   cmpplot        - Makes comparison plots for model and measured data.  
%   model_plots    - Makes plots for evaluating linear regression models.  
%   pickp          - Implements manual selection of points on a line plot.  
%   plot3d         - Makes three-dimensional plots using data arranged for linear regression.  
%   plotbode       - Draws Bode plots.
%   plotfdata      - Makes plots of fdata variables.
%   plotmesh       - Makes three-dimensional mesh plots for polynomial models.  
%   plotpest       - Plots parameter estimates and 95 percent confidence intervals.  
%   plotpesth      - Plots parameter estimate history with 95 percent confidence intervals.  
%   plotprob       - Makes a diagnostic cumulative probability plot.  
%   plotsurf       - Makes three-dimensional surface plots for polynomial models.  
%   plotwtd        - Plots segments of wind tunnel data.  
%   sid_plot_color - Defines standard SIDPAC plot line colors.
%   sid_plot_grid  - Defines standard SIDPAC grid line characteristics.
%   sid_plot_lines - Defines standard SIDPAC plot line characteristics.
%   sid_plot_setup - Standard SIDPAC plot set-up.  
%   sidbook_plot   - Makes standard plots for the SIDPAC textbook.  
%
% Real-Time Methods
%   rft            - Computes the recursive discrete Fourier transform of a time series.  
%   rlesq          - Recursive least squares linear regression.  
%   rqr            - Recursive QR matrix decomposition.
%   rqzr           - Recursive QR matrix decomposition for least squares.
%   rtpid          - Real-time parameter estimation using least squares in the frequency domain.
%   slesq          - Sequential least squares linear regression.  
%
% Sensor Position Correction
%   ab_cor         - Corrects angle of attack and sideslip angle measurements to the aircraft CG. 
%   accel_cor      - Corrects translational accelerometer measurements to the aircraft CG.  
%
% Signal Processing
%   alias          - Computes frequency aliasing resulting from discrete-time sampling. 
%   alias_freqs    - Computes frequencies that can be aliased by discrete-time sampling. 
%   csmep          - Computes smoothed endpoints for a noisy time series using a local cubic least squares fit.  
%   cubic_dtrend   - Computes a cubic detrend function for a noisy time series.  
%   daub4          - Implements a fourth-order Daubechies wavelet transform filter.  
%   daub6          - Implements a sixth-order Daubechies wavelet transform filter.  
%   derfilt        - Derivative filter.  
%   deriv          - Smoothed numerical differentiation.  
%   deriva         - Smoothed numerical differentiation for arbitrary sampling intervals.  
%   fdfilt         - Implements filtering in the frequency domain.  
%   finde          - Finds local extrema of a time series. 
%   lsmep          - Local endpoint smoothing.  
%   mavg           - Computes the moving average of a time series.
%   nderiv         - Generalized version of deriv.m, with selectable neighboring points and model order.  
%   rtfilt         - Real-time discrete filter.
%   smep           - Computes smoothed endpoints for a measured time series.  
%   szep           - Fixes smoothed endpoints of time series to zero.  
%   ulag           - Applies a selected time shift to a time series.  
%   xsmep          - Local endpoint smoothing, excluding the endpoint data.  
%   wt             - Implements selected discrete wavelet transform filters and inverses.  
%   zep            - Fixes endpoints of a time series to zero.  
%
% Simulation
%   dlsims         - Numerically solves discrete-time linear difference equations.  
%   dtfsim         - Computes response for discrete-time transfer function models.  
%   lsims          - Numerically integrates state-space model differential equations.  
%   lsys_deq       - Computes state derivatives for linear equations of motion.  
%   tfsim          - Computes response from transfer function models.  
%
% Utilities
%   avds_save      - Saves flight data in AVDS format for playback.
%   axesrot        - Finds vector components in a rotated coordinate system.
%   ba2tp          - Convert beta and alpha to total alpha and aerodynamic phi.
%   binom          - Computes the n choose k binomial coefficient.
%   compixz        - Computes the product of inertia from ground test data.
%   cvec           - Makes any input vector into a column vector.  
%   dcm2euler      - Converts direction cosine matrix dcm to Euler angles. 
%   dcm2q          - Converts direction cosine matrix dcm to quaternion q. 
%   edit_data      - Edits wind tunnel data points.  
%   euler_limit    - Limits Euler angles to defined ranges.  
%   euler2dcm      - Converts Euler angles ea to direction cosine matrix dcm. 
%   euler2q        - Converts quaternion q to Euler angles.  
%   fac            - Computes n factorial.
%   fcn_header     - Standard header template for SIDPAC functions.
%   fdata2fds      - Converts from standard fdata matrix format to standard fds data structure format.  
%   fdata_limits   - Finds maximum and minimum values of fdata variables.
%   fds_init       - Initializes a standard data structure.  
%   find_val       - Finds the number of distinct values of an independent variable in wind tunnel data.  
%   fixdrop        - Interpolates to repair data dropouts, using a graphical interface.  
%   gauss          - Computes values of a Gaussian probability density function.  
%   int1           - One-dimensional linear interpolation.  
%   int2           - Two-dimensional linear interpolation.  
%   int3           - Three-dimensional linear interpolation.  
%   loadasc        - Loads ASCII data into the MATLAB® workspace in linear regression format.  
%   loadflat       - Loads ASCII data into the MATLAB® workspace.  
%   milstd         - Computes and plots longitudinal flying qualities level prediction, according to MIL-STD 1797A.  
%   misvd          - Computes robust matrix inverse using singular value decomposition.  
%   model_disp     - Displays parameter estimation results.  
%   mods           - Computes the remainder of n/d, where d is an integer.
%   qconj          - Converts the conjugate of quaternion q.  
%   qmult          - Quaternion multiplication.  
%   qrot           - Quaternion rotation of input vector x.  
%   q2dcm          - Converts quaternion q to direction cosine matrix dcm.  
%   q2euler        - Converts quaternion q to Euler angles.  
%   rotat          - Rotates a 3D vector.
%   roundd         - Rounds to ndec decimal places.  
%   sclx           - Scales regressors to the interval [-1,1].  
%   script_header  - Standard header template for SIDPAC scripts.
%   sidpac_setup   - Set up MATLAB path to include SIDPAC  
%   sincs          - Computes the value of sin(x)/x.  
%   startup        - Set-up for SIDPAC.  
%   tchk           - Makes checks on the time vector t. 
%   tp2ba          - Convert total alpha and aerodynamic phi to alpha and beta.
%   unit           - Finds the unit vector for a given vector.  
