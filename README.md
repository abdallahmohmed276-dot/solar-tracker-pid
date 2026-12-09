# Solar Tracker PID

Solar tracker model in MATLAB/Simulink: a PID controller drives a panel to follow a moving sun angle through a limited servo.

![Solar tracker block diagram](solar-tracker-block-diagram.png)

## Overview

- **Reference:** sun angle 60 sin(0.15t), so the target swings between -60 and +60 degrees
- **Controller:** PID with P = 4, I = 0.8, D = 0.5 acting on the tracking error
- **Actuator:** servo saturation at ±65 degrees
- **Panel:** first-order positioning model, transfer function 1 / (0.8s + 1)
- **Logging:** sun angle and panel angle muxed to the scope and to `tracker_data` in the workspace
- **Simulation:** 20 s with the ode45 solver

## Model structure

| Block | Type | Role |
| --- | --- | --- |
| `Sun Angle` | Sine Wave | Reference angle, amplitude 60, frequency 0.15 rad/s |
| `Error` | Sum (+-) | Sun angle minus panel angle |
| `PID Controller` | PID Controller | P = 4, I = 0.8, D = 0.5 |
| `Servo Limit` | Saturation | Clamps the servo command to ±65 degrees |
| `Solar Panel` | Transfer Fcn | Panel positioning dynamics, 1 / (0.8s + 1) |
| `Mux` | Mux (2 inputs) | Combines sun angle and panel angle |
| `Scope` | Scope | Live trace during the simulation |
| `To Workspace` | To Workspace | Logs both signals as `tracker_data` |

Signal path: `Sun Angle -> Error -> PID Controller -> Servo Limit -> Solar Panel -> Error`, with the sun angle and the panel angle muxed to the scope and to `tracker_data`.

Sign convention: the sun angle enters the `Error` block's + port and the panel angle its - port, so the error is sun minus panel. When the panel lags behind, the error stays positive and the controller keeps driving it forward, which is the negative feedback that makes the tracker follow the sun.

## Parameters

| Parameter | Value |
| --- | --- |
| Sun angle | 60 sin(0.15 t) degrees |
| Proportional gain (P) | 4 |
| Integral gain (I) | 0.8 |
| Derivative gain (D) | 0.5 |
| Servo limit | ±65 degrees |
| Panel time constant | 0.8 s (1 / (0.8s + 1)) |
| Stop time | 20 s |
| Solver | ode45 |

## Results

![Sun angle and panel angle](solar-tracker-response.png)

*Response reproduced from the model's own parameters and controller gains. It is a re-plot of the simulated behaviour, not a screenshot taken inside MATLAB; running `solar_tracker_pid.m` produces the real MATLAB figure from the model.*

The panel starts at rest and picks up the sun angle within the first few seconds. After that it tracks the reference to within about 6 degrees for the rest of the 20 s run, lagging slightly at the peak because the panel is a first-order system and the servo only has to work hard during the fast parts of the sweep.

## Files

| File | Description |
| --- | --- |
| `Solar_Tracker_PID.slx` | Simulink model |
| `solar_tracker_pid.m` | Script that rebuilds the model, simulates it and plots the response |
| `solar-tracker-block-diagram.png` | Block diagram of the model |
| `solar-tracker-response.png` | Response figure |

GitHub cannot preview Simulink files, which is why the block diagram is included as an image.

## How to run

Requires MATLAB with Simulink (base Simulink only, no extra toolboxes).

**Option 1, open the model:** open `Solar_Tracker_PID.slx` in Simulink and press Run. The traces appear in `Scope` and both signals are logged as `tracker_data`.

**Option 2, rebuild from script:** put the folder on the MATLAB path and run `solar_tracker_pid.m`. The script creates the model from scratch, simulates it and plots the sun angle against the panel angle. Note that it deletes and recreates `Solar_Tracker_PID.slx` as part of the build.
