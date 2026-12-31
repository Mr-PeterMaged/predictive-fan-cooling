# Predictive fan cooling for buildings

A whole-house fan that decides when to bring in cool outside air, using a physical house model and a 24-hour weather forecast. Simulated for a full year in 15 cities. Built in MATLAB, Simulink and Simscape (R2019b). Based on [MathWorks challenge project 161](https://github.com/mathworks/MATLAB-Simulink-Challenge-Project-Hub/tree/main/projects/Intelligent%20Fan%20Air%20Cooling%20System).

![Cities](results/cities.png)

## Main results

Hours above 27 °C in 2023, and electricity for cooling to 27 °C:

| City | Too hot, closed house | Too hot, predictive fan | Air conditioner | With predictive fan | Saving |
|---|---|---|---|---|---|
| Cairo | 4,800 h | 2,828 h | 2,672 kWh | 2,007 kWh | 25% |
| Alexandria | 4,632 h | 2,371 h | 1,905 kWh | 1,398 kWh | 27% |
| Madrid | 1,881 h | 621 h | 766 kWh | 394 kWh | 49% |
| São Paulo | 2,414 h | 293 h | 546 kWh | 207 kWh | 62% |
| Nairobi | 2,207 h | 0 h | 355 kWh | 47 kWh | 87% |
| Singapore | 8,749 h | 7,403 h | 2,932 kWh | 2,764 kWh | 6% |

- The fan nearly replaces the air conditioner in Nairobi, Mexico City, Denver and Berlin. In Riyadh, Aswan and Singapore it is only a small help.
- Compared with a simple rule (run when it is cooler outside), prediction gives almost the same comfort with 30% less fan energy over all cities. The simple rule is slightly more comfortable.
- In humid cities the fan also brings in moist air. In Singapore it always runs with a dew point above 18 °C, in Alexandria 71% of the time (by fan energy). The electricity to remove that moisture is not counted, so savings there are optimistic.

## How it works

- **House.** Two zones, each with air and heavy walls that store heat, exchanging heat with each other, the sun and the outside.
- **Fan.** The airflow comes from the point where the fan curve meets the resistance of the house. Airflow follows speed; power follows speed cubed.
- **Rule.** Run at full speed when outside is cooler and the house is above 22 °C.
- **Predictive control.** Every hour, simulate the next 24 hours for 13 plans (fan speed and how far to cool the house) and use the best. The forecast includes a random error of about 1.5 °C.

## Checks

- Steady temperatures match a hand calculation, and cooling energy matches the heat balance to 0.002%.
- The fast yearly model matches a closed-loop Simscape model to 0.03 °C RMS over ten summer days.

![Verification](results/verification.png)

## Run it

```matlab
run_tests           % all checks, under 1 min
run_cities          % 15 cities, about 4 min with 4 workers
build_house_model   % regenerate house_fan.slx
```

Needed: Simulink and Simscape. Parallel Computing Toolbox makes `run_cities` faster.

## Limits

- The house is an assumed 100 m² heavy building, not calibrated against measurements. A light building stores less cold and gains less.
- "Temperature" is the average of air and wall temperature. The air conditioner holds air at 27 °C, so warm walls can still push this value slightly above 27 °C.
- Humidity is reported but not controlled. Noise, security and air quality with open windows are not considered.
- One weather year, 2023.

## Data and licence

Weather: [NASA POWER](https://power.larc.nasa.gov/) hourly data. These data were obtained from the NASA Langley Research Center (LaRC) POWER Project funded through the NASA Earth Science/Applied Science Program. Code: [MIT](LICENSE).
