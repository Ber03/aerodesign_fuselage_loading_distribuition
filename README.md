================================================================================
AERODESIGN AIRCRAFT STRUCTURAL & DYNAMIC LOAD ANALYSIS PIPELINE
================================================================================

Author:      Bernardo Ribeiro Mendes (bemendes2003@gmail.com)
Date:        November 2026
Environment: MATLAB


--------------------------------------------------------------------------------
1. OVERVIEW
--------------------------------------------------------------------------------
This repository contains a modular suite of MATLAB scripts designed to perform 
a complete 6-DOF dynamic load analysis, internal force/moment distribution and 
thin-walled structural stress calculation for an SAE AeroDesign aircraft fuselage.

The pipeline progresses from basic mass/inertia definitions and external 
flight/ground load cases down to tension along the discretized fuselage structure.


--------------------------------------------------------------------------------
2. COORDINATE SYSTEM & CONVENTIONS
--------------------------------------------------------------------------------
All scripts strictly adhere to the following right-handed body-fixed reference 
frame:

  * X-axis: Longitudinal axis along the fuselage length, pointing from nose 
            to tail (+x aft).
  * Y-axis: Lateral axis along the main wingspan, pointing left to right when 
            looking toward the nose (+y starboard/right).
  * Z-axis: Vertical axis, pointing upwards to downwards (+z down).

Key Abbreviations (Portuguese / Engineering Context):
  * Ofus, Osurf, Oeng, Otdpa : Local coordinate origins for the Fuselage, 
                               Aerodynamic Surfaces, Engine, and Auxiliary 
                               Landing Gear, respectively.
  * CGt                      : Global Center of Gravity of the full aircraft.
  * tdpa                     : Trem de Pouso Auxiliar (Auxiliary / Nose Gear).
  * tdpp (_r/_l/_d/_e)       : Trem de Pouso Principal (Main Landing Gear - 
                               Right/Direito and Left/Esquerdo).
  * eh / ev                  : Empenagem Horizontal (Horizontal Stabilizer) 
                               and Empenagem Vertical (Vertical Stabilizer).


--------------------------------------------------------------------------------
3. EXECUTION ORDER & PIPELINE ARCHITECTURE
--------------------------------------------------------------------------------
Because the scripts pass intermediate data via .mat files, they MUST be 
executed in the following sequential order:

  [1] geo_inertia.m
         |
         v
  [2] full_body_dynamics.m  <-- (Requires external 'loads.csv')
         |
         +-----------------------+-----------------------+
         v                       v                       v
  [3a] loads_surfaces.m   [3b] loads_engine.m     [3c] loads_tdpa.m
         |                       |                       |   (Any order)
         +-----------------------+-----------------------+
                                 |
                 +---------------+---------------+
                 v                               v
     (Optional) loads_fuselage.m         [4] distribution_loads_fuselage.m
     (Equilibrium Verification)                  |
                                                 v
                                         [5] stress_fuselage.m
                                                 |
                                                 v
                                         [6] graphs.m


--------------------------------------------------------------------------------
4. DETAILED SCRIPT DESCRIPTIONS
--------------------------------------------------------------------------------

STEP 1: geo_inertia.m
  * Purpose: Defines component masses, inertia tensors, local CG positions, 
    and attachment/loading coordinates. Uses the Parallel Axis Theorem 
    (Steiner's Theorem) to compute total aircraft mass (m_t), global CG 
    (r_CGt_Ofus), and the global inertia tensor (Im_t).
  * Inputs: Hardcoded geometric and mass properties (in g, mm, and g*mm^2, 
    automatically converted to SI units: kg, m, kg*m^2).
  * Outputs:
      - data_fullbody_PropGeo.mat (Global properties and lever arms to CGt)
      - data_elements_PropGeo.mat (Component masses, inertias, and positions)
  * Verification: Prints static moment error to console (must be ~0).

STEP 2: full_body_dynamics.m
  * Purpose: Solves the 6-DOF Newton-Euler equations of motion for the rigid 
    aircraft across all operational load cases (ground operations, flight 
    envelope, maneuvers, engine runs) to find linear accelerations (a_CGt) 
    and angular accelerations (alpha), accounting for gyroscopic coupling 
    (omega x (I * omega)).
  * Inputs:
      - loads.csv (External table containing velocities, attitude angles, 
        angular rates, engine thrust/torque, landing gear reactions, and 
        aerodynamic forces/moments).
      - data_fullbody_PropGeo.mat
  * Outputs:
      - data_fullbody_accel.mat (a_CGt, alpha)
      - data_loads_ext.mat (Transformed external forces/moments in body axes)

STEP 3: Component Load Transference (Run in any order)
  These three scripts isolate individual subsystems and calculate the reaction 
  forces and moments transferred to their respective fuselage attachment 
  points, accounting for tangential (alpha x r), centripetal (omega x (omega x r)), 
  and gyroscopic accelerations.

  * loads_surfaces.m
      - Transfers aerodynamic and inertial loads from the wing, horizontal 
        tail, and vertical tail to the fuselage attachment (r_Osurf_Ofus).
      - Output: loads_trans_surfaces.mat
  * loads_engine.m
      - Transfers propeller thrust, torque, and engine inertial loads to the 
        firewall/engine mount (r_Oeng_Ofus).
      - Output: loads_trans_engine.mat
  * loads_tdpa.m
      - Transfers nose/tail wheel ground reactions and gear inertial loads to 
        its fuselage mount (r_Otdpa_Ofus).
      - Output: loads_trans_tdpa.mat

STEP 4: Fuselage Equilibrium & Internal Load Distribution
  * loads_fuselage.m (Optional Verification Script)
      - Performs a global 6-DOF dynamic equilibrium check on the isolated 
        fuselage free-body diagram. Prints sum_F_error and sum_M_error to the 
        console -- values must be near zero to confirm load transference 
        consistency before discretizing the beam.
  * distribution_loads_fuselage.m
      - Models the fuselage as a 1D beam discretized into N_nodes (default: 80) 
        from nose to tail. Assumes a trapezoidal mass and inertia distribution 
        matching the fuselage's longitudinal CG eccentricity. Integrates 
        inertial and point-transferred loads along the x-axis to obtain 
        internal axial forces (Nx), shear forces (Vy, Vz), torsion (Mx), and 
        bending moments (My, Mz).
      - Outputs: dist_loads_fuselage.mat, trans_loads.xlsx
      - Verification: Prints boundary forces/moments at node 1 (x_i) and 
        node N (x_f), which should converge to ~0.

STEP 5: stress_fuselage.m
  * Purpose: Discretizes the rectangular thin-walled cross-section (h_sec x 
    w_sec, wall thickness wall_thic) along the fuselage length into a 3D 
    surface mesh (X_grid, Y_grid, Z_grid). Computes:
      - Normal Stresses (Sigma_total): Axial (Sigma_Nx) + Bending (Sigma_My, 
        Sigma_Mz).
      - Shear Stresses (Tau_total): Bredt-Batho closed-section torsion 
        (Tau_Mx) + Transverse shear flow (Tau_Vy, Tau_Vz).
  * Inputs: data_loads_ext.mat, dist_loads_fuselage.mat
  * Outputs: data_all_fus.mat (Contains the 'fuselage' struct array with 
    complete stress tensors for all load conditions) and 3D stress contour 
    plots for a selected condition (cond_plot).

STEP 6: Post-Processing
  * graphs.m
      - Generates publication-ready 2D internal load diagrams (Normal/Torsion, 
        Shear-y/Bending-z, Shear-z/Bending-y) grouped by flight regime (Ground 
        Operations, Flight Envelope, Maneuvers, Engine) alongside 3D stress 
        surface plots.
      - Inputs: data_all_fus.mat
      - Outputs: High-resolution (300 DPI) .png figures when save_case = 1.


--------------------------------------------------------------------------------
5. IMPORTANT CONFIGURATION & USAGE NOTES
--------------------------------------------------------------------------------

1. Enabling File Exports (save_case):
   Every script contains a 'save_case' toggle near the top (1 = save .mat/.png 
   outputs, 0 = dry run without saving). Note that stress_laminate.m defaults 
   to save_case = 0; switch it to 1 if you need data_laminate.mat saved to disk.

2. External Input File Requirement (loads.csv):
   Ensure 'loads.csv' is present in the working directory before running Step 2. 
   It must contain the headers:
   Desc, att_ang, V, w_y, Ft_eng, Mt_eng, F_H_tdpa, F_L_tdpa, F_V_tdpa, 
   F_H_tdpp_d, F_V_tdpp_d, F_L_tdpp_d, F_H_tdpp_e, F_V_tdpp_e, F_L_tdpp_e, 
   L_w, D_w, M_wx, M_wy, L_eh, D_eh, M_eh, L_ev, M_ev.

3. Load Condition Grouping (graphs.m):
   The array div_cond = [7, 10, 17, 18] in graphs.m defines the row indices 
   separating different operational regimes in loads.csv:
     - Conditions 1-7   : Ground operations (Operacao em solo)
     - Conditions 8-10  : Flight envelope (Envelope)
     - Conditions 11-17 : Maneuvers (Manobras)
     - Condition 18     : Engine static/critical test (Motor)
   (Update div_cond if rows are added or removed from loads.csv.)

================================================================================
