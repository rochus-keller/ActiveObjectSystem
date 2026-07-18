qemu-system-i386 \
  -kernel ../output/image.bin \
  -append 'BootVol1="SYS AosFS IDE0" AosFS="AosDiskVolumes.New AosDiskFS.NewFS" DWidth=1024 DHeight=768 DDepth=32 TraceModules=1 BootSystem="SEQ AosDisplayVBE.Install;AosKeyboard.Install;AosMousePS2.Install;AosOberonInput.Install"' \
  -debugcon stdio \
  -vga std -no-reboot \
  -drive file=../output/drive.img,format=raw 
  

