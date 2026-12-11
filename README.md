# Straight, U- and S-shaped pipes in a geothermal storage: live demo and code

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25104878.svg)](https://doi.org/10.5281/zenodo.25104878)

**Live demo: https://paulhonore.github.io/geothermal-pipes-demo/**

Does the layout of the heat exchanger pipes change how much heat a geothermal storage can take up? The page compares straight, U-shaped and S-shaped pipes of equal total length, diameter and pumping power. You choose two layouts, plan one week of charging, waiting and discharging, and watch the temperature field, the stored heat and the outlet temperature. The report can be read inside the page and as [PDF](report/pipe_structures.pdf).

**At equal total pipe length, diameter and pumping power, straight parallel pipes stored the most heat:** a U or S pipe turning at the side walls only ties with them while charging (within 0.3 %), and in a daily charge and discharge cycle every U and S layout stored 3–17 % less.

The repository contains the page, the report and the MATLAB code which produces the figures and tables of the report. The code behind the web page itself is not part of it.

![Pipe structures: straight pipes, U pipe and S pipe](report/figures/layouts.png)

## How to run

Requirements: MATLAB (developed with R2025b), no additional toolboxes.

1. Download the repository with **Code → Download ZIP** and unpack it.
2. In MATLAB, change to the unpacked folder.
3. Run the main file:

```matlab
run_all
```

`run_all.m` is the only file you need to start. It adds the folders to the MATLAB
path and calls the scripts below one after the other. The run takes between one and
three hours and saves about 1 GB of intermediate MATLAB files.

For a first test of about one minute, which produces only the first two figures:

```matlab
run_all('quick')
```

## What `run_all` calls

| step | script | result in the report | file in `report` |
|---|---|---|---|
| 1 | `layouts_figure` | Figure 1 | `figures/layouts.png` |
| 2 | `example_matrix` | Figure 2 | `figures/matrix.png` |
| 3 | `compare_pipes` | Figures 6–8 | `figures/charge.png`, `pauses.png`, `daily.png`, `blocks.png`, `legs.png` |
| 4 | `matched_study` | Table 1, Figures 3–4 | `tables/matched.tex`, `figures/matched_fields.png`, `matched.png` |
| 5 | `matched_study(4)` | check with a finer grid | – |
| 6 | `corner_study` | Table 2, Figure 5 | `tables/corners.tex`, `figures/corners.png` |

The numbers are also written as csv files to `results`.

## Model in short

- Vertical cross section 10 m x 1 m (depth 10 m): heat conduction in soil and water,
  plus transport with the flow inside the pipes. Insulated top and sides, heat
  exchange with the underground at the bottom.
- Charging: inlet 40 °C. Waiting: pump off. Discharging: the same 25 kW is taken out
  of the storage for every layout.
- A pipe is described by **lanes**, the lists of cells the water passes from inlet to
  outlet, so straight, U and S pipes share one construction of the system matrices.

## Code

| file | content |
|---|---|
| `run_all.m` | main file |
| `code/pipe_setup.m` | all parameters |
| `code/storage_grid.m` | grid of the cross section |
| `code/build_system.m` | system matrices for given lanes |
| `code/straight_pipes.m` | straight pipes in parallel |
| `code/u_pipe.m`, `code/u_pipes.m` | one U pipe; two or three U pipes in layers |
| `code/s_pipe.m` | S-shaped (serpentine) pipe |
| `code/serpent_lanes.m` | path of the water through a serpentine |
| `code/all_layouts.m` | the ten layouts of the first comparison |
| `code/matched_cases.m`, `code/matched_pipe.m` | layouts of equal total pipe length |
| `code/week_schedule.m` | the weekly plans |
| `code/simulate_week.m` | one week of operation (implicit Euler) |
| `code/compare_pipes.m`, `code/compare_figures.m` | comparison of the ten layouts and its figures |
| `code/matched_study.m` | comparison at equal length and pumping power |
| `code/corner_study.m` | position of the bends |
| `code/layouts_figure.m`, `code/example_matrix.m` | figures of the structures and matrices |
| `code/plot_field.m` | plot of a temperature field |
| `code/newfig.m`, `code/save_fig.m`, `code/write_table.m` | figure and table helpers |
| `report/` | report (PDF and LaTeX), its figures and tables |
| `results/` | numbers as csv files |

## Results at equal pipe length

Stored heat after one week in kWh.

| length | layout | charging all week | with pauses | daily cycle |
|---|---|---|---|---|
| 20 m | 2 straight pipes | 1322 | 1278 | 1010 |
| 20 m | 1 U pipe | 1320 | 1275 | 980 |
| 30 m | 3 straight pipes | 1390 | 1346 | 1134 |
| 30 m | S pipe, 3 legs | 1389 | 1344 | 1095 |
| 30 m | S pipe, 4 legs | 1283 | 1235 | 992 |
| 30 m | 2 U pipes | 1190 | 1149 | 945 |
| 50 m | 5 straight pipes | 1518 | 1466 | 1264 |
| 50 m | S pipe, 5 legs | 1517 | 1465 | 1225 |
| 50 m | S pipe, 6 legs | 1465 | 1411 | 1168 |
| 50 m | 3 U pipes | 1392 | 1343 | 1136 |

## Method

Heat equation on the vertical cross section of the storage with convection in the
pipes, finite volumes with first-order upwinding, implicit Euler time stepping. The
storage model is that of the base papers [1] and [2], which consider straight
pipes; here it is extended to U-shaped and S-shaped pipes.

## How to cite

Use **Cite this repository** on this page, generated from
[CITATION.cff](CITATION.cff):

> P. H. Takam, *Straight, U- and S-Shaped Pipes in a Geothermal Storage: MATLAB
> Code*, version 1.0.0, 2026,
> <https://github.com/paulhonore/geothermal-storage-pipe-structures>.

## License

[MIT License](LICENSE), © 2026 Paul Honore Takam.

## References

1. P. H. Takam, R. Wunderlich and O. Menoukeu Pamen, *Modeling and simulation of the input-output behavior of a geothermal energy storage*, Math. Methods Appl. Sci. 47 (2024), 371–396, doi:[10.1002/mma.9661](https://doi.org/10.1002/mma.9661).
2. P. H. Takam and R. Wunderlich, *Numerical simulation of the input-output behavior of a geothermal energy storage*, Energies 18 (2025), 1558, doi:[10.3390/en18061558](https://doi.org/10.3390/en18061558).

## Cite

See [CITATION.cff](CITATION.cff). Takam, P. H. (2026). *Geothermal storage: impact of the pipe layout on the stored energy. Interactive demo and code*. https://paulhonore.github.io/geothermal-pipes-demo/ https://doi.org/10.5281/zenodo.25104878

## License

The page and the report are released under [CC BY 4.0](LICENSE), the MATLAB code in `code/` and `run_all.m` under the [MIT License](code/LICENSE).
