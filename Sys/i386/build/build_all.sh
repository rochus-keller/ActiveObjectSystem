#!/bin/bash

set -e

# copy all source files to the drive staging
cp ../../../rootfs/* ../output/drive
cp ../*.Mod ../output/drive
cp ../../*.Mod ../output/drive

cp ../../../Oberon/Aos.Kernel.Mod ../output/drive
cp ../../../Oberon/Aos.Modules.Mod ../output/drive
cp ../../../Oberon/Aos.Files.Mod ../output/drive
cp ../../../Oberon/Objects.Mod ../output/drive
cp ../../../Oberon/WM.Display.Mod ../output/drive
cp ../../../Oberon/WM.Input.Mod ../output/drive
cp ../../../Oberon/Aos.Viewers.Mod ../output/drive
cp ../../../Oberon/refactor/Fonts.Mod ../output/drive
cp ../../../Oberon/Texts.Mod ../output/drive
cp ../../../Oberon/Aos.Oberon.Mod ../output/drive
cp ../../../Oberon/MenuViewers.Mod ../output/drive
cp ../../../Oberon/TextFrames.Mod ../output/drive
cp ../../../Oberon/Aos.System.Mod ../output/drive
cp ../../../Oberon/i386/Bitmaps.Mod ../output/drive
cp ../../../Oberon/Out.Mod ../output/drive
cp ../../../Oberon/refactor/Pictures.Mod ../output/drive
cp ../../../Oberon/i386/Aos.Centronics.Mod ../output/drive
cp ../../../Oberon/Printer.Mod ../output/drive
cp ../../../Oberon/Dates.Mod ../output/drive
cp ../../../Oberon/Strings.Mod ../output/drive
cp ../../../Oberon/AosOberonInput.Mod ../output/drive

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

