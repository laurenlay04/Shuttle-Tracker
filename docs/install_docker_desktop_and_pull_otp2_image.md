# SCRUM-81: Install Docker Desktop & pull OTP2 Image
## Install Docker Desktop
1) Go to: https://www.docker.com/products/docker-desktop/
2) Download appropriate image for local computer.
3) Run executable and follow installation instructions.

## Pull OTP2 Image
1) Go to: https://hub.docker.com/r/opentripplanner/opentripplanner/
2) In the "Tag summary" panel on the web page, change the value of the dropdown called "Recent tags" to latest.
2) Run the command shown: "docker pull opentripplanner/opentripplanner:latest"

## Ensuring Docker Image Runs
1) Create a new directory at: "C:\otp-data".
2) Enter the following command into your terminal (if on Windows): `docker run --rm -v C:\otp-data:/var/opentripplanner -e JAVA_TOOL_OPTIONS="-Xmx4g" opentripplanner/opentripplanner:latest --build --save`
* If not using created directory in step 1, replace "C:\otp-data" in the command above with the directory path of the .zip and .pbf data files.

3) Enter the following command into your terminal (if on Windows): `docker run -it --rm -p 8080:8080 -v C:\otp-data:/var/opentripplanner -e JAVA_TOOL_OPTIONS="-Xmx4g" opentripplanner/opentripplanner:latest --load`
* If not using created directory in step 1, replace "C:\otp-data" in the command above with the directory path of the .zip and .pbf data files.

4) Access local instance of OTP here: http://localhost:8080

5) If the "OTP Debug" page is present, the Docker image successfully ran.