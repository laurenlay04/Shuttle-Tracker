# SCRUM-81: Install Docker Desktop & pull OTP2 Image
## Install Docker Desktop
1) Go to: https://www.docker.com/products/docker-desktop/
2) Download appropriate image for your local computer (MacOS Apple Silicon, MacOS Intel Chip, Windows AMD64, Windows ARM64, etc.)
3) Run the downloaded executable and follow the installation wizard.

## Pull OTP2 Image
1) Go to: https://hub.docker.com/r/opentripplanner/opentripplanner/
2) In the "Tag summary" panel on the web page, change the value of the dropdown called "Recent tags" to latest.
3) Run the command shown: "docker pull opentripplanner/opentripplanner:latest" to download the latest Docker image of OpenTripPlanner.
4) To verify that the OpenTripPlanner image was successfully downloaded, open the Docker Desktop application on your computer and navigate to the "Images" tab (which is visible on the left side of the application window). You should see "opentripplanner" listed with a tag of "latest".