#!/bin/bash

VMDIR=''
VMNAME=''
VMOS=''
RAMv=''	#RAM size MB
CPUv=''	#CPU size
Vram='' #VRAM size MB
HDNAME=''
HDSIZE=''	#HD size MB
#NICCNT #Number of NIC interfaces
NICOPTS=("nat" "bridged" "intnet" "hostonly")
ISOPTH='' # Path to ISO FILE

#funcs

function vmmake (){
	read -e -p "Enter VM name: " VMNAME
	read -e -p "Enter OS Type(1 to see options): " VMOS
	if [ $VMOS = '1' ]; then
		vboxmanage list ostypes | more
		read VMOS
	fi
	echo "Creating VM..."
	vboxmanage createvm --name $VMNAME --ostype $VMOS --register
	
	
}

function vmhardware (){
	# CPU, RAM & VRAM	
	read -e -p "Enter CPU count: " CPUv
	read -e -p "Enter RAM size (MB): " RAMv
	read -e -p "Enter VRAM size (MB): " Vram
	vboxmanage modifyvm $VMNAME --memory=$RAMv --cpus=$CPUv --vram=$Vram

}

function vmstorage (){
	VMDIR=$(vboxmanage list systemproperties | awk -F ': ' '/Default machine folder:/ {gsub(/^ +/, "", $2); print $2}')
	VMDIR="$VMDIR$VMNAME/"
	
	# HD Make/Mount
	HDNAME="$VMDIR$VMNAME.vdi"
	echo "HDNAME=$HDNAME"
	read -e -p "Enter Storage size (MB): " HDSIZE
	vboxmanage createhd --filename $HDNAME --size $HDSIZE
	vboxmanage storagectl $VMNAME --name "SATA Controller" --add sata --controller IntelAHCI
	vboxmanage storageattach $VMNAME --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium $HDNAME
}

function getiso (){
	read -e -p "Enter path to ISO file: " ISOPTH
	vboxmanage storagectl $VMNAME --name "IDE Controller" --add ide
	vboxmanage storageattach $VMNAME --storagectl "IDE Controller" --port 0 --device 0 --type dvddrive --medium $ISOPTH
}

function nicopts (){
	read -e -p "Enter Number of Network Interfaces: " NICCNT
	echo ""
	nicmake
}

function nicmake (){
	cnt=1
	bcnt=1
	while [ $cnt -le $NICCNT ]; do
		nicop=0
		
		# Display NIC options
		for i in "${NICOPTS[@]}"; do
			echo "$nicop: ${NICOPTS[$nicop]}"
			nicop=$((nicop+1))
		done
		
		read -e -p "Enter NIC Type (ex. 1): " NICTYPE
		echo ""
		NICTYPE=${NICOPTS[$NICTYPE]}

		#Create NIC interface
		vboxmanage modifyvm $VMNAME --nic$cnt=$NICTYPE
		echo ""

		#Bridged setup
		if [ $NICTYPE = 'bridged' ] ; then
			ip link show
			read -e -p "Enter interface for bridge: " BINT
			vboxmanage modifyvm $VMNAME --bridge-adapter$bcnt=$BINT
			bcnt=$((bcnt+1))
		fi
		cnt=$((cnt+1))
	done
}

function setvrde (){
	read -e -p "Enable VRDE? (y/N) " VRDE
	case $VRDE in 
		Y|y)
			vrdeconf
			;;
		*)
			echo "VDRE Not Set"
			;;
	esac
}

function vrdeconf(){
	echo "Enter VRDE Port"
	read -e -p "(Default: 3389)" VRPORT
	read -e -p "Enter IP: " VRIP
	echo "Enabling VDRE"
	vboxmanage modifyvm $VMNAME --vrde on --vrdeport $VRPORT --vrdeaddress $VRIP
}

function useconf (){
	$VBDIR
	read -e -p "Enter Path to Config: " CONFPTH
	source $CONFPTH
	echo "Creating VM..."
	vboxmanage createvm --name $VMNAME --ostype $VMOS --register
	
	echo "Modifying Hardware..."	
	vboxmanage modifyvm $VMNAME --memory=$RAMv --cpus=$CPUv --vram=$Vram

	echo "Creating/Mounting Storage"
	VMDIR=$(vboxmanage list systemproperties | awk -F ': ' '/Default machine folder:/ {gsub(/^ +/, "", $2); print $2}')
	VMDIR="$VMDIR/$VMNAME/"
	HDNAME="$VMDIR/$VMNAME.vdi"
	vboxmanage createhd --filename $HDNAME --size $HDSIZE
	vboxmanage storagectl $VMNAME --name "SATA Controller" --add sata --controller IntelAHCI
	vboxmanage storageattach $VMNAME --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium $HDNAME
	
	echo "Creating NIC..."
	nicmake

	echo "Adding ISO Image"
	vboxmanage storagectl $VMNAME --name "IDE Controller" --add ide
	vboxmanage storageattach $VMNAME --storagectl "IDE Controller" --port 0 --device 0 --type dvddrive --medium $ISOPTH

	case $VRDE in
		Y|y)
			echo "Enabling VRDE"
			vboxmanage modifyvm $VMNAME --vrde=on
			;;
		*)
			echo "VDRE Not Set"
	esac
}

function vmstart () {
	read -e -p "Start VM? (y/N) "
}

### Create VM ###
echo ""
printf "#### VM Cr8 Beta v.1 ####\n# Automating VM Creation #\n### To Prove That I can ###\n"	
echo ""

read -e -p "Would you like to import a config? (y/N) " CONFY
case $CONFY in
	Y|y)
		useconf
		;;
	*)
		vmmake

		### Modify VM Hardware ###

		vmhardware

		### Make/Mount Storage ###

		vmstorage
		
		### Create NIC ###

		nicopts


		### VDRE ###

		setvrde

		### ISO Image ###

		getiso
		;;
esac

