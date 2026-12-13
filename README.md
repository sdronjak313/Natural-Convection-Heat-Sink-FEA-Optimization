# Natural-Convection Heat Sink Design: FEA-Driven Optimization

Design of an extruded aluminium heat sink (EN AW-6060 T6) for two power modules mounted through a cabinet wall and cooled by natural convection. The project combines hand calculations, a validated Ansys thermal model, a coupled thermal-structural analysis, mesh convergence studies and a workshop drawing.

**Result:** a 1.327 kg profile (base 4 mm, 9 fins, 47 mm fin height) with a peak module temperature of **79.27 °C** against an 80 °C limit, fastened with one round and five slotted holes so that thermal expansion does not overload the bolts.

> The full report (PDF) is in the [`PDF/`](PDF/) folder.

---

## Table of contents

1. [Problem statement](#1-problem-statement)
2. [Model validation and verification](#2-model-validation-and-verification)
3. [Loads and assumptions](#3-loads-and-assumptions)
4. [Hand calculation and first design](#4-hand-calculation-and-first-design)
5. [Ansys model](#5-ansys-model)
6. [Design iterations](#6-design-iterations)
7. [Mesh convergence and final checks](#7-mesh-convergence-and-final-checks)
8. [Workshop drawing and conclusions](#8-workshop-drawing-and-conclusions)
9. [Repository contents and references](#9-repository-contents-and-references)

---

## 1. Problem statement

Two power modules dissipate a combined 65 W. They are bolted to the heat sink, which is mounted through the wall of an electrical cabinet. The goal is the **lightest heat sink that meets all requirements below**.

### Design inputs

| Quantity | Symbol | Value |
|---|---|---|
| Total power loss | P<sub>d</sub> | 65 W |
| Ambient air temperature | T<sub>a</sub> | 35.0 °C |
| Number of modules | n<sub>m</sub> | 2 (footprint 60 mm × 50 mm each) |
| Heat flux at each footprint | q | 10 833 W/m² |
| Base width | W | 150 mm |
| Base height = fin length | L | 340 mm |
| Material | – | EN AW-6060 T6 (k = 210 W/(m·K), f<sub>o</sub> = 140 MPa, E = 70 GPa, ν = 0.33, α = 23·10⁻⁶ 1/K, ρ = 2700 kg/m³) |
| Fin thickness | t<sub>f</sub> | 2.0 mm |
| Allowable temperature | T<sub>max,allow</sub> | 80 °C |
| Mounting (assembly) temperature | T<sub>0</sub> | 20 °C |

The modules are centered on the base midline (x = 75 mm) at y = L/3 = 113.3 mm and y = 2L/3 = 226.7 mm.

### Requirements

| ID | Requirement | Limit |
|---|---|---|
| REQ1 | Peak temperature T<sub>max</sub> under the modules | ≤ 80 °C |
| REQ2 | Equivalent stress (EN 1999-1-1): 1.5·σ<sub>eq</sub> ≤ f<sub>o</sub>/γ<sub>M1</sub> | ≤ 140/1.10 = 127.3 MPa |
| REQ3 | M6 8.8 bolt load (EN 1993-1-8): 1.5·F<sub>v</sub> ≤ F<sub>v,Rd</sub> | ≤ 7718 N |
| REQ4 | Flatness of module footprints (max u<sub>z</sub> − min u<sub>z</sub>) | ≤ 0.05 mm |
| REQ5 | Manufacturability: H<sub>f</sub>/s ≤ 10 and edge distance e ≥ 1.2·d<sub>0</sub> | e ≥ 7.92 mm |

---

## 2. Model validation and verification

Two different checks are used, for two different purposes:

- **Validation** asks whether the model describes the physics: simulation results are compared with measurements.
- **Verification** asks whether the model is solved correctly: results are compared with a closed-form solution.

The thermal model is **validated** against a measured plate-fin heat sink ("V5") from the literature [1]. The thermal-stress model is **verified** on a uniformly heated plate with a known analytical solution.

### 2.1 Thermal model validation (heat sink V5)

V5 geometry: base 123 × 6 mm, 11 fins of 3 × 30 mm with 9 mm gaps, length 100 mm. Measured: T<sub>b</sub> = 50.0 °C, T<sub>a</sub> = 29.02 °C, Q = 9.22 W. Conductivity was assumed to be k = 200 W/(m·K), since it is not given in the paper.

Hand calculation with the Bar-Cohen and Rohsenow correlation [2] for isothermal vertical channels (air properties at 40 °C film temperature):

```
Ra_s = g·β·ΔT·s³ / (ν·a) = 1213
El   = Ra_s · s/L         = 109.2
Nu_s = [576/El² + 2.873/El^0.5]^-0.5 = 1.759
h_BR = Nu_s · k_a / s     = 5.22 W/(m²K)     →  Q ≈ 9.03 W
```

The V5 model was built in Ansys as an extruded profile with a fixed temperature on the base underside and convection on all other surfaces. The run was repeated for three values of h: Churchill-Chu, Bar-Cohen-Rohsenow, and the value back-calculated from the experiment.

<p align="center">
  <img src="photo/mreza_3mm.png" width="48%" alt="V5 mesh, 3 mm elements">
  <img src="photo/temperatura_V5.png" width="48%" alt="V5 temperature field">
</p>
<p align="center"><em>V5 heat sink: (left) 3 mm hexahedral mesh, (right) temperature field for h<sub>BR</sub>. The entire heat sink spans only 0.25 K, so the fins are practically isothermal.</em></p>

<p align="center">
  <img src="photo/probe_reaction.png" width="60%" alt="Reaction probe on V5">
</p>
<p align="center"><em>Heat flow through the base read with a Reaction Probe.</em></p>

**Mesh convergence (h<sub>BR</sub>):**

| Element size | 4 mm | 3 mm | 2.5 mm |
|---|---|---|---|
| Nodes | 22 808 | 42 669 | 90 498 |
| Q [W] | 9.0264 | 9.0261 | 9.0259 |
| TC1 [°C] | 49.972 | 49.972 | 49.972 |
| TC3 [°C] | 49.77 | 49.77 | 49.77 |

**Comparison with measurement (finest mesh):**

| Convection coefficient | h [W/(m²K)] | Q hand [W] | Q Ansys [W] | Error vs. 9.22 W |
|---|---|---|---|---|
| Churchill-Chu | 5.11 | 8.84 | 8.837 | −4.15 % |
| **Bar-Cohen-Rohsenow** | **5.22** | **9.03** | **9.026** | **−2.10 %** |
| Experimental (back-calculated) | 5.46 | 9.46 | 9.439 | +2.37 % |

The experimental h is derived from the same measurement, so it proves nothing by itself. The correlation used in the design, **h<sub>BR</sub>, is the one that counts as validated**: it predicts 2.1 % less heat flow than measured, within the measurement uncertainty (about 3 %) and on the conservative side.

### 2.2 Thermal stress verification

A 100 × 100 × 5 mm aluminium plate is heated uniformly by ΔT = 50 K.

- **Free plate:** expands without stress, σ = 0.
- **In-plane constrained plate:** plane stress σ<sub>x</sub> = σ<sub>y</sub> = −Eα·ΔT/(1 − ν) = −120.1 MPa.

Ansys gives 120.15 MPa for the constrained plate (deviation 0.04 %) and zero stress for the free plate.

<p align="center">
  <img src="photo/vonmises_ploca.png" width="45%" alt="Von Mises stress in constrained plate">
</p>
<p align="center"><em>Equivalent stress in the constrained plate: uniform 120.15 MPa.</em></p>

### 2.3 Acceptance criteria

| Criterion | Quantity | Limit | Achieved | Status |
|---|---|---|---|---|
| Mesh convergence | Change in Q between the two finest meshes | < 0.5 % | 0.002 % | passed |
| Verification (thermal) | Q Ansys vs. hand calculation, same h | < 3.0 % | 0.04 % | passed |
| Validation (Q) | Q Ansys (h<sub>BR</sub>) vs. 9.22 W | < 5.0 % | −2.10 % | passed |
| Validation (T) | Max deviation TC1–TC4 from measurement | ±0.5 K | 0.37 K | passed |
| Verification (stress) | Stress in constrained plate | < 1.0 % | 0.04 % | passed |

### 2.4 What carries over to the heat sink model

- A single convection coefficient from the Bar-Cohen-Rohsenow correlation, applied to all surfaces exposed to air.
- A coupled analysis chain: Steady-State Thermal → Static Structural, with reference temperature 20 °C.
- The key lesson from the stress check: **stress depends on what the supports constrain, not on the temperature alone.**

---

## 3. Loads and assumptions

- **Heat flux** on each module footprint: q = P<sub>d</sub> / (n<sub>m</sub>·A<sub>m</sub>) = 65 / (2 · 0.060 · 0.050) = 10 833 W/m².
- The cabinet-side face of the base is **adiabatic** except for the module footprints.
- All air-exposed surfaces (fin sides, fin tips, base between fins, outer base edges) use natural convection with one h value at T<sub>a</sub> = 35.0 °C.
- **Radiation is neglected** in the baseline model, which is conservative (see [section 7.3](#73-radiation-sensitivity-study)).
- Following EN 1990 [3], the thermal action is a variable load. A partial factor **γ<sub>Q</sub> = 1.5** is applied to stress and bolt force (ultimate limit state). Temperature and flatness use 1.0 (serviceability).
- Thermal action is the only load: no bolt preload, no external force.

---

## 4. Hand calculation and first design

### 4.1 Heat transfer coefficient and base temperature

Since h depends on the base temperature, and the base temperature depends on h, the calculation is iterative. A fixed-point iteration with under-relaxation, T<sub>b</sub><sup>(k+1)</sup> = 0.5·(T<sub>b</sub><sup>(k)</sup> + T<sub>b,new</sub><sup>(k)</sup>), converges in about nine steps.

First guess: t<sub>b</sub> = 4 mm, H<sub>f</sub> = 60 mm, N = 10 fins.

```
s    = (W − N·t_f)/(N − 1) = 14.44 mm
A_f  = 0.4148 m²,  A_b = 0.0442 m²
h    = 4.56 W/(m²K),   η_f = 0.975
T_b  = T_a + P_d / [h·(A_b + η_f·A_f)] = 66.8 °C,   mass = 1.65 kg
```

### 4.2 Choosing the number of fins

The iteration was repeated for N = 6…16 and H<sub>f</sub> = 30, 45, 60 mm.

<p align="center">
  <img src="photo/temperatura_rebra_N.png" width="75%" alt="Base temperature vs number of fins">
</p>
<p align="center"><em>Mean base temperature vs. number of fins for three fin heights (t<sub>b</sub> = 4 mm, W = 150 mm, L = 340 mm, T<sub>a</sub> = 35 °C).</em></p>

Two opposing effects appear. More fins add heat-transfer area, so T<sub>b</sub> falls up to about N = 13 (thermal optimum 64.2 °C for H<sub>f</sub> = 60 mm). Beyond that, the channels narrow, the boundary layers merge and h drops faster than the area grows.

**The thermal optimum is not buildable.** M6 bolts pass through the first and last channel and the washer is 12 mm wide, so the channel must be about s ≥ 13 mm. For W = 150 mm and t<sub>f</sub> = 2 mm this limits the design to **N ≤ 10**. With N = 10, H<sub>f</sub> = 30 mm gives 85.1 °C (too hot) and 45 mm gives 73.5 °C (only 6.5 K margin), so the starting point was N = 10, H<sub>f</sub> = 60 mm. The base thickness is the minimum, 4 mm, because the temperature drop through it is negligible and each extra millimetre adds about 0.14 kg.

### 4.3 Heat spreading under the modules

The modules cover only 11.8 % of the base, so the area under them runs hotter than the mean base temperature.

- Conduction drop through the base: Δ T = q·t<sub>b</sub>/k = 0.21 K (negligible).
- Treating the base as a fin with an equivalent coefficient h<sub>eff</sub> = 40.1 W/(m²K) gives a spreading length of 145 mm, nearly twice W/2 = 75 mm.

So the base spreads heat effectively and T<sub>max</sub> should be only a few kelvin above T<sub>b</sub>. The FE model gives the exact value.

### 4.4 Thermal expansion: why fastening matters

During operation the heat sink warms from 20 °C to about 66.8 °C (ΔT = 46.8 K) while the cabinet wall stays cold and rigid. If the heat sink is bolted rigidly in all six round holes (**option A**), expansion is blocked:

```
σ_Ed   = γ_Q · E·α·ΔT / (1 − ν) = 169 MPa  >  127.3 MPa      (yield exceeded)
F_v,Ed ≈ γ_Q · E·α·ΔT·A_1/2 / 3 = 34 kN     ≫  7.72 kN        (bolt capacity)
```

Thicker bases or taller fins do not help: the constrained stress is independent of cross-section size, and the bolt force even grows with it. The solution is **option B: one round hole fixes the position, five slotted holes (6.6 × 9 mm) are aligned toward it**, so the base grows freely and stress stays far below yield.

### 4.5 Slotted holes and edge distances

Bolt axes sit at the middle of the first and last channel: x<sub>1</sub> = t<sub>f</sub> + s/2 and x<sub>2</sub> = W − x<sub>1</sub>, at y = 15, 170 and 325 mm. The reference round hole (Ø6.6 mm) is at the middle of the right edge. The farthest hole is 203.3 mm away, so its thermal movement is only δ = α·ΔT·L = 0.22 mm, while a 6.6 × 9 mm slot offers ±1.2 mm of travel.

There is no room for a wrench between the fins, so **ISO 4762 socket-head cap screws** (head Ø10 mm) and a hex key are used.

---

## 5. Ansys model

### 5.1 Geometry

The model is parametric in SpaceClaim: the cross-section is sketched in the xz-plane (base W × t<sub>b</sub>, one fin, linear pattern of N fins at pitch s + t<sub>f</sub>) and extruded by L = 340 mm along the vertical y-axis. The free parameters are t<sub>b</sub>, H<sub>f</sub> and N; s follows from them.

On the cabinet side of the base:

- Six Ø6.6 mm holes with Ø6.6/Ø12 mm **imprinted washer rings**.
- Two imprinted 50 × 60 mm **module footprints** centered at (75; 113.3) and (75; 226.7) mm.

Imprinting only splits faces: supports act on the washer rings, heat flux on the footprints, and temperature and flatness are read on the footprints.

<p align="center">
  <img src="photo/geometrija.png" width="35%" alt="Final heat sink geometry">
</p>
<p align="center"><em>Final geometry (t<sub>b</sub> = 4 mm, H<sub>f</sub> = 47 mm, total height 51 mm, N = 9).</em></p>

### 5.2 Thermal analysis

- Heat flux q = 10 833 W/m² on both footprints.
- Convection with h from section 4.1 (recomputed per variant, since it depends on s) at 35.0 °C on all air-exposed surfaces.
- Remaining cabinet-side surface is adiabatic.
- After every solve, a Reaction Probe on all convective faces must return 65 W (heat balance check).

### 5.3 Structural analysis and supports

The temperature field is imported as *Imported Body Temperature* into Static Structural, with reference temperature 20 °C. The only thing that differs between the two fastening options is the support definition on the washer rings:

- **Option A (all round):** Fixed Support on all six rings.
- **Option B (1 round + 5 slotted):** Fixed Support on the round hole ring; on the other five, a Displacement in a local coordinate system whose x-axis points toward the round hole (the slot direction): u<sub>x</sub> free, u<sub>y</sub> = 0, u<sub>z</sub> = 0.

<p align="center">
  <img src="photo/Fixed_Support_front.png" width="48%" alt="Fixed supports (option A)">
  <img src="photo/koordinatni_sistemi_displacement.png" width="48%" alt="Local coordinate systems for slotted holes (option B)">
</p>
<p align="center"><em>Supports seen from the cabinet side. Left: all six rings fixed (A). Right: one fixed ring plus five slot-aligned displacement supports (B).</em></p>

<p align="center">
  <img src="photo/Mash.png" width="40%" alt="Mesh refinement around washer ring">
</p>
<p align="center"><em>Locally refined mesh around a washer ring, where the stress gradient is highest.</em></p>

Note that fixing the slotted holes as well would reproduce option A, not B. Over-constraining is *not* conservative for thermal stress.

### 5.4 Results extracted per variant

- T<sub>max</sub> on both footprints (the larger governs).
- Von Mises stress at a distance t<sub>b</sub> from the ring edge (to avoid the singularity at the support edge, see section 7.1).
- Bolt force (Force Reaction on the ring, in-plane component).
- Footprint flatness (max − min u<sub>z</sub>).
- Model checks: sum of reactions = 0, heat balance = 65 W.

---

## 6. Design iterations

Starting from the hand-calculated geometry (R1, R2), each variant was checked with both fastening options (same temperature field, only supports differ), then mass was reduced step by step (shorter fins, fewer fins) until a requirement failed.

| Variant | t<sub>b</sub> [mm] | H<sub>f</sub> [mm] | N | Fastening | Mass [kg] | T<sub>max</sub> [°C] | 1.5σ<sub>eq</sub> [MPa] | 1.5F<sub>v</sub> [N] | Flatness [mm] | Meets REQ1–5 |
|---|---|---|---|---|---|---|---|---|---|---|
| R1 | 4 | 60 | 10 | A | 1.652 | 72.76 | 512 | 41 532 | 0.042 | no (REQ2, REQ3) |
| R2 | 4 | 60 | 10 | B | 1.652 | 72.76 | 48.5 | 411 | 0.0028 | yes |
| R4 | 4 | 45 | 9 | B | 1.294 | 82.02 | 59.4 | 495 | 0.0035 | no (REQ1) |
| R5 | 4 | 50 | 8 | B | 1.285 | 82.32 | 61.5 | 527 | 0.0036 | no (REQ1) |
| S03 | 4 | 55 | 8 | B | 1.359 | 79.88 / 80.04* | 57.2 | 515 | 0.0037 | no (REQ1)* |
| **R6** | **4** | **47** | **9** | **B** | **1.327** | **79.27** | **58.5** | **517** | **0.0022** | **yes** |

\* S03 is just under the limit on the medium mesh (79.88 °C) but exceeds it on the fine mesh (80.04 °C), so it cannot be trusted. R6 was verified on the fine mesh.

### Effect of the fastening option

R1 and R2 are the same heat sink with the same temperature field. With all-round holes (A), stress and bolt force exceed their limits several times over and flatness is close to its limit. With slotted holes (B), stress is raised only around the single round hole, and stress, force and flatness all drop by more than an order of magnitude (note the different color scales). The hand estimate from section 4.4 (169 MPa, 34 kN) predicted the right order of magnitude; Ansys gives larger values because the base also expands in the second direction.

<p align="center">
  <img src="photo/Von_mises_a.png" width="48%" alt="Von Mises stress, option A">
  <img src="photo/Von_mises_b.png" width="48%" alt="Von Mises stress, option B">
</p>
<p align="center">
  <img src="photo/Pomeranje_po_z_osi%28a%29.png" width="48%" alt="Out-of-plane displacement, option A">
  <img src="photo/Pomeranje_po_z_osi%28b%29.png" width="48%" alt="Out-of-plane displacement, option B">
</p>
<p align="center"><em>Top: equivalent stress for option A (left) and B (right). Bottom: out-of-plane displacement u<sub>z</sub> of the base inner face. Peak values at ring edges are singularities and are not used for assessment.</em></p>

### Choosing the final variant

With fastening B, stress is about half its limit, bolt force below 8 % and flatness below 10 %, so **mass is limited only by REQ1 (temperature)**. R2 is too heavy: the FE peak temperature is 72.76 °C, about 6 K above the hand-calculated base mean of 66.8 °C. Reducing mass pushes R4 and R5 above 80 °C and S03 over the limit on a fine mesh. **R6** (4 mm base, 9 fins, 47 mm fins, s = 16.5 mm) is the lightest variant that passes every check, and is about 20 % lighter than the starting point.

Thicker bases were not simulated, because the hand estimate shows the conduction drop through the base is negligible.

---

## 7. Mesh convergence and final checks

### 7.1 Mesh convergence for the final variant

| Mesh (body / ring) [mm] | Nodes | T<sub>max</sub> [°C] | ΔT<sub>max</sub> [%] | σ<sub>max, ring</sub> [MPa] | Δσ [%] |
|---|---|---|---|---|---|
| coarse 8 / 3.0 | 55 196 | 79.245 | – | 182.60 | – |
| medium 5.0 / 2.0 | 60 122 | 79.255 | 0.013 | 187.44 | 2.7 |
| fine 3.5 / 1.5 | 119 882 | 79.268 | 0.016 | 209.57 | 11.8 |

Temperature is mesh independent (0.023 K, about 0.03 %, between coarsest and finest). The peak stress at the ring edge, however, **does not converge**. It keeps growing with refinement, which is the classic sign of a **stress singularity**: the support is applied along an edge, so theoretical stress there tends to infinity. For REQ2, stress is therefore read at a distance t<sub>b</sub> from the ring edge (on a circle of radius 6 + 4 = 10 mm around the hole axis), where the result no longer depends on the mesh.

The edge value of about 210 MPa exceeds the 140 MPa yield strength, but this is an artifact of the idealized rigid edge support, not a real stress. In reality the material would yield locally and redistribute the load.

<p align="center">
  <img src="photo/Napon%20prsten.png" width="40%" alt="Stress around washer ring">
  <img src="photo/Napon_tecenja.png" width="55%" alt="Stress-strain diagram">
</p>
<p align="center"><em>Left: stress around the round-hole ring on the fine mesh, with the maximum at the support edge (singularity). Right: stress-strain diagram of EN AW-6060 T6 with the 140 MPa yield limit.</em></p>

### 7.2 Requirement check for the final design

Stresses and forces already include γ<sub>Q</sub> = 1.5. η is the ratio of value to limit (inverted for the edge distance).

| Requirement | Value | Limit | η |
|---|---|---|---|
| REQ1: T<sub>max</sub> at module footprint | 79.27 °C | 80 °C | 0.99 |
| REQ2: 1.5·σ<sub>eq</sub> | 58.5 MPa | 127.3 MPa | 0.46 |
| REQ3: 1.5·F<sub>v</sub> (M6 8.8 bolt) | 517 N | 7718 N | 0.07 |
| REQ4: footprint flatness | 0.0022 mm | 0.05 mm | 0.04 |
| REQ5: H<sub>f</sub>/s; edge distance e | 2.85; 10.25 mm | 10; 7.92 mm | 0.28; 0.77 |

Final design: t<sub>b</sub> = 4 mm, H<sub>f</sub> = 47 mm (51 mm total profile height), N = 9, s = 16.5 mm, h = 4.84 W/(m²K), mass 1.327 kg, bolts at x = 10.25 and 139.75 mm, y = 15, 170, 325 mm. Heat balance closes at 65.0 W and the sum of reactions is zero.

**REQ1 governs**, with only 0.73 K of margin. This is considered sufficient because the remaining uncertainty is covered twice over: the correlation under-predicts heat flow by about 2 % (validation on V5), and radiation, which would lower the temperature considerably, is neglected.

<p align="center">
  <img src="photo/Temperatura.png" width="40%" alt="Temperature field of the final design">
</p>
<p align="center"><em>Final design temperature field: the hottest region is under the module footprints (79.27 °C); the base edges are much cooler.</em></p>

### 7.3 Radiation sensitivity study

| Case | T<sub>max</sub> [°C] | Q<sub>conv</sub> [W] | Q<sub>rad</sub> [W] |
|---|---|---|---|
| No radiation (design basis) | 79.268 | 64.998 | 0 |
| Radiation, every surface sees the surroundings (ε = 0.85) | 57.608 | 28.827 | 36.216 |

The second case is **too optimistic**: in Ansys every surface "sees" only the ambient, while in reality the fin sides face neighboring fins at almost the same temperature and exchange little heat. A more realistic estimate uses only the **envelope** area A<sub>env</sub> = W·L + 2(H<sub>f</sub> + t<sub>b</sub>)L + 2W(H<sub>f</sub> + t<sub>b</sub>) = 0.101 m²:

```
Q_rad ≈ ε·σ·A_env·(T_b⁴ − T_a⁴) ≈ 26 W   (about 40 % of the losses)
```

That would lower the base temperature by roughly ten kelvin. The baseline without radiation is therefore safely conservative, which is why the small margin in REQ1 is not a risk.

---

## 8. Workshop drawing and conclusions

### 8.1 Drawing

The workshop drawing of the final variant (source files in [`SolidWorks/`](SolidWorks/), PDF in [`PDF/`](PDF/)) shows overall size 150 × 340 mm, the fin cross-section (Detail A: t<sub>f</sub> = 2 mm, t<sub>b</sub> = 4 mm, H<sub>f</sub> = 47 mm), the bolt hole pattern (Detail B: axes 10.25 mm from the edge, at y = 15, 170, 325 mm), one Ø6.6 round hole and five 6.6 × 9 mm slots (R3.3) pointing toward it, and the two 50 × 60 mm module footprints.

Notes: EN AW-6060 T6, mass 1.327 kg, general tolerances ISO 2768-m, footprint flatness 0.05 mm (ISO 1101), Ra ≤ 1.6 µm. Fasteners: ISO 4762 M6 8.8 with Ø12 mm washers.

<p align="center">
  <img src="photo/Hladnjak_tc.png" width="70%" alt="Workshop drawing">
</p>
<p align="center"><em>Workshop drawing of the final heat sink (variant R6).</em></p>

### 8.2 Conclusions

- **REQ1 (temperature) governs the design**: 79.27 °C against 80 °C, a margin of only 0.73 K.
- **Fastening is decisive for the mechanical requirements.** With all-round holes, restrained expansion drives stress and bolt force far past their limits; slotted holes reduce them by more than an order of magnitude. Making the base thicker or the fins taller does not solve this.
- Lighter variants fail REQ1 (R4 at 82.02 °C, R5 at 82.32 °C, S03 at 80.04 °C on a fine mesh).
- Manufacturability has comfortable margin: H<sub>f</sub>/s = 2.85 (limit 10), edge distance 10.25 mm (minimum 7.92 mm).

### 8.3 Limitations

- h comes from a correlation and is applied as a constant, not from CFD. Validation on V5 shows it is about 2 % conservative.
- Radiation is neglected in the baseline (a realistic envelope-based estimate is about 26 W, around 40 % of the losses).
- The stress at the washer ring edge is a mesh-dependent singularity; REQ2 uses the stress read away from the singularity.
- Bolts and washers are not modelled, and there is no preload or friction. In reality a tightened bolt holds the base by friction, so slip starts only when the thermal force overcomes it. This is not captured.
- Not included: thermal paste resistance and chip junction temperature (check separately against the manufacturer's limit), thermal fatigue of bolts under power cycling, gasket between base and wall, and heating of the cabinet wall.
- Only steady state under a single load case was considered. Transients, dust and fouling, and orientations other than vertical (which change the flow and h) were not analyzed.

---

## 9. Repository contents and references

| Folder | Contents |
|---|---|
| [`PDF/`](PDF/) | Full report and workshop drawing (PDF) |
| [`Ansys/`](Ansys/) | Ansys Workbench project: V5 validation, stress verification, fastening variants A/B, mesh convergence, radiation study |
| [`MatLab/`](MatLab/) | Iterative calculation of h and T<sub>b</sub>(N, H<sub>f</sub>) |
| [`SolidWorks/`](SolidWorks/) | CAD model and workshop drawing of the final heat sink |
| [`Exel Tables/`](Exel%20Tables/) | Tabulated results and design-variant data |
| [`photo/`](photo/) | Figures used in this README |

```
.
├── README.md
├── LICENSE
├── Ansys/
├── Exel Tables/
├── MatLab/
├── PDF/
├── SolidWorks/
└── photo/
```

### References

1. M. Kirinčić, T. Fadiga, B. Delač, *Experimental-Numerical Investigation of Natural Convection from a Plate Fin Heat Sink with Correlation Assessment*, Thermo, 5(4), 57, 2025.
2. A. Bar-Cohen, W. M. Rohsenow, *Thermally optimum spacing of vertical, natural convection cooled, parallel plates*, Journal of Heat Transfer, 106(1), pp. 116–123, 1984.
3. EN 1990: Eurocode: Basis of structural design, CEN, 2002.
4. EN 1999-1-1: Eurocode 9: Design of aluminium structures, Part 1-1: General structural rules, CEN, 2007.
5. EN 1993-1-8: Eurocode 3: Design of steel structures, Part 1-8: Design of joints, CEN, 2005.
6. T. L. Bergman, A. S. Lavine, F. P. Incropera, D. P. DeWitt, *Fundamentals of Heat and Mass Transfer*, Wiley.

### Tools

Ansys Workbench (SpaceClaim, Steady-State Thermal, Static Structural), MATLAB, SolidWorks, LaTeX.
