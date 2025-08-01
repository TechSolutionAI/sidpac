% F-16 Nonlinear Simulation
%
% Files
%
%   f16_aero             - Computes non-dimensional aerodynamic coefficients for the F-16 aircraft.
%   f16_aero_setup       - Generates aerodynamic data tables for the F-16 aircraft.  
%
%   f16_engine           - Computes engine thrust forces and moments for the F-16 aircraft.  
%   f16_engine_setup     - Generates engine thrust data tables for the F-16 aircraft.  
%   f16_pdot             - Computes the rate of change in power level for the F-16 aircraft.
%   f16_rtau             - Computes thrust lag reciprocal time constant for the F-16 aircraft.
%   f16_tgear            - Implements throttle gearing for the F-16 aircraft.  
%
%   f16_avds_matlab_sim  - F-16 nonlinear simulation using the data interface between AVDS and MATLAB.  
%   f16_fds_init         - Initializes a standard data structure for the F-16 aircraft.  
%
%   f16_fltdatsel        - Arranges F-16 nonlinear aircraft simulation data in standard SIDPAC format.
%   f16_props            - Defines F-16 mass and geometry properties.  
%   f16_setup            - Generates data tables for the F-16 aircraft.  
%   fly_f16              - Runs the F-16 nonlinear simulation in real time with AVDS connection.
%
%   f16_chk_cases        - Computes and verifies check cases for the F-16 aircraft.
%   gen_f16_model        - Trims the F-16 nonlinear simulation and generates linear models using finite differences.
%
