# NetLogo Simulations

This repository contains NetLogo simulation models. Each simulation is kept in
its own folder alongside any notes or requirements specific to that model.

## Repository contents

| Folder | Simulation | Files |
| --- | --- | --- |
| [`circletraffic/`](./circletraffic/) | Circle Traffic: cars move around a circular track, slowing for traffic ahead. | [`circle_traffic.nlogo`](./circletraffic/circle_traffic.nlogo), [`README.md`](./circletraffic/README.md), [`requirements.md`](./circletraffic/requirements.md) |

## Run a simulation in NetLogo Desktop

1. Install and open [NetLogo Desktop](https://www.netlogo.org/download/).
2. Open the simulation's `.nlogo` file. For example, open
   `circletraffic/circle_traffic.nlogo` from this repository.
3. In the **Interface** tab, click **Setup** to initialize the model.
4. Click **Go** to start the simulation. Click **Go** again to stop it.
5. Adjust the controls as desired. For Circle Traffic, use **Setup** again
   after changing the number of cars to recreate the cars with the new count.

No separate build or dependency-install step is needed for the included model.

## Open a simulation in NetLogo Web

1. Open [NetLogo Web](https://www.netlogoweb.org/) and choose **Launch**.
2. In the NetLogo Web editor, choose **Upload a Model**.
3. Select the model's `.nlogo` file on your computer, for example
   `circletraffic/circle_traffic.nlogo`.
4. When the model opens, click **Setup**, then **Go**.

NetLogo Web opens the selected file in your browser; the file is not uploaded
to or saved on a NetLogo server. Keep the original in this repository. To save
changes made in the web editor, use its export options to download a model or
an HTML version.

NetLogo Web supports fewer features than NetLogo Desktop. If a model does not
open or behave as expected, check the conversion message and try it in the
desktop app. See the [NetLogo Web FAQ](https://www.netlogoweb.org/docs/faq)
for details on supported features and sharing.

