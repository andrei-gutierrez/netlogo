# Circle Traffic

This model demonstrates a counterintuitive traffic effect: raising the cars'
speed limit can make the traffic flow less smoothly and reduce the average
speed of all cars. Once a traffic jam forms, lowering the speed limit can help
the traffic recover.

## Run the experiment
Use Netlogo web or download from the official project:
### Netlogo Web:
1. Go to [NetLogo Web](https://netlogoweb.org/launch)
2. Upload the file `circle_traffic.nlogo`
3. Click Start with the initial values
4. Click Setup to initialize 
### Netlogo Desktop:
1. Download the official [NetLogo Desktop](https://netlogoweb.org/).
2. Install the one available for your operating system.

### The simulation
1. Click **Setup**, then click **Go**.
2. Let the cars circulate until their speeds settle.
3. While the model is running, slowly raise **car-speed** in small steps.
   Pause briefly after each change and watch the **Average Speed** monitor
   and **Real-Time Average Speed** plot.
4. Continue raising the speed limit until average speed drops sharply and
   cars stop or bunch up.
5. Lower **car-speed** gradually and give the model time to respond. Observe
   whether average speed recovers as cars begin moving again.

The speed limit can be adjusted while **Go** is running; you do not need to
click **Setup** after changing it. Click **Setup** to reset the experiment
before trying again. For a useful comparison, repeat with the other car count
and keep the remaining controls at their default values.

## Why can a higher speed limit cause a jam?

Cars accelerate toward the selected speed limit, but they must slow down when
they get too close to the car ahead. The model's braking zone grows with the
speed limit, so raising the limit changes when cars begin slowing. With 7 or 10
cars on the circular track, these speed changes can cause cars to bunch
together and stop. A stopped car waits until the gap ahead reaches the
**min-restart-distance** before moving again, which can make a jam persist
after it starts.

Lowering the speed limit reduces the target speeds. As gaps open enough to
meet the restart distance, stopped cars can accelerate again and the average
speed may recover. The exact point at which the drop occurs depends on the
control settings and the evolving traffic pattern, so raise the limit
gradually and use the live plot to identify the transition.

## Controls and outputs

- **num-cars**: number of cars on the track. Try 7 or 10 for this experiment.
- **car-speed**: target maximum speed. Adjust this during the run.
- **deceleration-rate**: how quickly cars slow down when approaching traffic.
- **critical-distance**: gap at which a moving car stops.
- **min-restart-distance**: gap required before a stopped car starts moving.
- **Average Speed** monitor and **Real-Time Average Speed** plot: show the
  current mean speed and its history.
- **Stopped Cars** monitor: shows how many cars are stopped.

Each control has a slider and a numerical input. The model includes hooks for
future randomness, but its runtime acceleration and deceleration currently
include small random variations.

## The Famous Real-World Ring Experiment (Sugiyama et al., 2008): 
Physicists at Nagoya University recreated this exact setup in real life. They placed 22 cars on a 230-meter circular track and instructed drivers to maintain a steady 30 km/h. Within seconds, tiny fluctuations snowballed into a full stop-and-go jam. Lowering the target speed stabilized the gaps and eliminated the wave.
