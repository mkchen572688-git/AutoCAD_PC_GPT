# Software Matrix (initial scope)

Status labels: **Requested** = named by owner; **To verify** = exact release, edition, license or installation state not yet established; **Not approved for installation** = planning only.

| Group | Product | Requested release | Purpose | Preflight / verification |
|---|---|---:|---|---|
| Cadence | OrCAD Capture | 17.4 | Schematic capture | Exact ISR/hotfix, installed state, project compatibility |
| Cadence | Allegro PCB Editor | 17.4 | PCB layout | Exact ISR/hotfix, license feature, existing workspace |
| Cadence | Cadence License Manager | To verify | License service/client | Existing license server, port, license file location; never collect key contents |
| SI/PI | Cadence Sigrity | To verify | Signal/power integrity | Exact module/release and Allegro integration |
| RF | Keysight ADS | To verify | RF / microwave design and simulation | Release, license features, supported OS and integration |
| Mentor | Mentor Graphics Products | To verify | Product-specific EDA functions | Owner must identify exact products, releases and license source |
| PCB | Polar Si9000 | To verify | PCB impedance modeling | Exact edition/release and supported OS |
| PCB DFM | HQDFM | To verify | PCB manufacturability review | Exact vendor/product build and supported file formats |
| FPGA | Xilinx PDM | 2024.2 (as specified) | FPGA platform / device management | Confirm exact product naming, release and device family |
| FPGA docs | Xilinx DocNav | 2024.2 (as specified) | Documentation navigation | Confirm package/source and installed release |
| Open source | Gmsh | To verify | Mesh generation | Package source, version, Python/plugin needs |
| Open source | CalculiX | To verify | Finite element analysis | Solver build and pre/post-processing workflow |
| Open source | FreeCAD FEM | To verify | Mechanical structure analysis | FreeCAD release and solver integration |
| Open source | Verilator | To verify | HDL simulation / FPGA extension | Compiler/toolchain and supported HDL features |
| Open source | GTKWave | To verify | Digital waveform viewing | Version and waveform formats |
| Open source | OpenEMS | To verify | Electromagnetic simulation | Runtime dependencies and supported platform |
| Open source | scikit-rf | To verify | RF / network parameter analysis | Python environment and package isolation |
| Open source | Qucs-S | To verify | SPICE front-end / research aid | Backend solver and model-library compatibility |

## Required evidence before installation planning

1. Read-only PC audit: Windows build, CPU, RAM, GPU, storage and installed-software versions.
2. Existing EDA project formats and required backward compatibility.
3. Exact Mentor product names/releases.
4. Valid installer sources and license entitlement for each commercial product.
5. Disk-space requirements and installation locations, without moving existing data.
6. Vendor-supported OS / release compatibility, checked against official documentation.

## Installation order

**Not yet assigned.** The order depends on detected versions, license topology, integration dependencies and vendor support. Do not infer that all products can coexist simply because they are listed together.
