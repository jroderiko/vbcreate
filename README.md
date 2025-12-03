# vbcreate
Bash script for creating VirtualBox virtual machines from the command line.

# Usage
This script will prompt you for the following settings:
- Number of CPUs (threads)
- Amount of RAM (in MB)
- Amount of VRAM (in MB)
- Size for storage (in MB)
- Number of NIC interfaces
- Whether to enable VRDE (for remote access)
  - Which ports & IP address to listen on (if VRDE is enabled)
- The path to the ISO file you wish to mount

If using a config file, most of this can be automated. When creating the NIC interfaces, you'll be prompted for their adapter type. 
You'll also be prompted to set the port and IP address for VRDE if the option is enabled.
This can also be automated with some tweaking.

# Using the config
Copy the example config file and edit it to your liking. Each setting has it's own variable in the file. 
When setting the size for RAM, VRAM, and storage the "MB" must be ommited. 
The script will ask if you'd like to use the config at the start, and then prompt you for the path to the file.
The only interaction required is for configuring the network interfaces and VRDE.
