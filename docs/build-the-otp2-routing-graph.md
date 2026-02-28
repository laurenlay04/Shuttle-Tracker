# Scrum-86: Build the OTP2 routing graph
## Important Notice!
* This document assumes you have already followed the steps to install Docker Desktop, download the OpenTripPlanner Docker Image, and create a Docker container by following the instructions in the `install_docker_desktop_and_pull_otp2_image.md` documentation file.
## Windows Instructions
1) Navigate to the "otp-server/data" directory within the shared repository that you have cloned onto your machine.
2) Open PowerShell here.
3) Enter the following command: `docker run --rm -v ${PWD}:/var/opentripplanner -e JAVA_TOOL_OPTIONS="-Xmx4g" opentripplanner/opentripplanner:latest --build --save`
 * If using the older Command Prompt application instead, replace `${PWD}` in the above command with `%cd%`.
4) You should now see a file called "graph.obj" in the "otp-server/data" directory. **Note:** this file is only available locally and will not be pushed to (nor pulled from) the shared repository.
5) If you want to run the server, enter the following command: `docker run -it --rm -p 8080:8080 -v ${PWD}:/var/opentripplanner -e JAVA_TOOL_OPTIONS="-Xmx4g" opentripplanner/opentripplanner:latest --load`

## MacOS Instructions
1) Navigate to the "otp-server/data" directory within the shared repository that you have cloned onto your machine.
2) Open Terminal here.
3) Enter the following command: `docker run --rm --platform linux/amd64 \
  -v "$(pwd)":/var/opentripplanner \
  -e JAVA_OPTIONS="-Xmx4G" \
  opentripplanner/opentripplanner:latest \
  --build --save`
* **Note:** the instructions above are meant for Apple computers with Apple Silicon processors only (M1 or higher). For Intel-based Apple computers, please remove `--platform linux/amd64` from the above command.
4) You should now see a file called "graph.obj" in the "otp-server/data" directory. **Note:** this file is only available locally and will not be pushed to (nor pulled from) the shared repository.
5) If you want to run the server, enter the following command: `docker run --rm --platform linux/amd64 \
  -p 8080:8080 \
  -v "$(pwd)":/var/opentripplanner \
  -e JAVA_OPTIONS="-Xmx4G" \
  opentripplanner/opentripplanner:latest \
  --load --serve`
* **Note:** the instructions above are meant for Apple computers with Apple Silicon processors only (M1 or higher). For Intel-based Apple computers, remove `--platform linux/amd64` from the above command.