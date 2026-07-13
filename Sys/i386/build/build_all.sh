#!/bin/bash

set -e

# copy all source files to the drive staging
cp ../../../rootfs/* ../output/drive
cp ../*.Mod ../output/drive
cp ../../*.Mod ../output/drive

# Path to the list of modules
MODULES_FILE="Modules.txt"

# Loop through each line in the file
while IFS= read -r name || [[ -n "$name" ]]; do
    # Execute the command with the path prefix
    ../toolchain/op2 --aos "../output/drive/$name"
done < "$MODULES_FILE"

../toolchain/aosbootlinker --multiboot --enable-stack --autofix \
  AosBoot AosLocks AosOut AosMemory AosHeap AosInterrupts AosModules \
  AosActive AosProcessors AosKernel AosIO AosCommands AosFS AosLoader \
  AosTrap AosPlugins AosDisks AosCaches AosDiskVolumes AosClock AosDiskFS \
  PCI AosATADisks AosConsole

mv *.Obj ../output/drive
mv image.bin ../output

./add_files.sh ../output/drive.img ../output/drive

