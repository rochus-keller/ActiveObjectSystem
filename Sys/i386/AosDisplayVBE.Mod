(* 
  Native Bochs/QEMU DISPI (VBE) linear framebuffer display driver
 
  Programs the Bochs DISPI interface (as emulated by QEMU -vga std / bochs-display)
  directly, without any real-mode VESA BIOS call, and registers a linear framebuffer
  Display with AosDisplays.  The framebuffer physical address is taken from PCI BAR0
  of the VGA controller (found by class code), which SeaBIOS has already assigned.
  
  Config strings:
  	DWidth=1024	Display width  (default 1024)
  	DHeight=768	Display height (default 768)
  	DDepth=32	Display depth in bits: 16 or 32 (default 32)
  	
  (c) 2026 Rochus Keller <mailto:me@rochus-keller.ch>
  
  GNU General Public License Usage
  This file may be used under the terms of the GNU General Public
  License (GPL) versions 2.0 or 3.0 as published by the Free Software
  Foundation and appearing in the file LICENSE.GPL included in
  the packaging of this file. Please review the following information
  to ensure GNU General Public Licensing requirements will be met:
  http://www.fsf.org/licensing/licenses/info/GPLv2.html and
  http://www.gnu.org/copyleft/gpl.html.
*)

MODULE AosDisplayVBE; 

IMPORT SYSTEM, AosBoot, AosMemory, AosDisplays;

CONST
	DispiIndex = 01CEH; DispiData = 01CFH;
	IdxId = 0; IdxXRes = 1; IdxYRes = 2; IdxBpp = 3; IdxEnable = 4;
	IdxBank = 5; IdxVirtW = 6; IdxVirtH = 7; IdxXOff = 8; IdxYOff = 9;
	Disabled = 0; Enabled = 1; LfbEnabled = 40H;

	PciAddr = 0CF8H; PciData = 0CFCH;

VAR
	d: AosDisplays.Display;

PROCEDURE DispiWrite(index, value: LONGINT);
BEGIN
	SYSTEM.PORTOUT(DispiIndex, SYSTEM.VAL(INTEGER, SHORT(index)));
	SYSTEM.PORTOUT(DispiData, SYSTEM.VAL(INTEGER, SHORT(value)))
END DispiWrite;

PROCEDURE PciRead32(bus, dev, fkt, reg: LONGINT): LONGINT;
VAR addr, val: LONGINT;
BEGIN
	addr := SYSTEM.VAL(LONGINT, {31}) + bus*10000H + dev*800H + fkt*100H
		+ SYSTEM.VAL(LONGINT, SYSTEM.VAL(SET, reg) * {2..7});
	SYSTEM.PORTOUT(PciAddr, addr);
	SYSTEM.PORTIN(PciData, val);
	RETURN val
END PciRead32;

(* Find the VGA display controller (base class 03) and return its BAR0 (LFB). *)
PROCEDURE FindLFB(): LONGINT;
VAR bus, dev, id, class, bar: LONGINT;
BEGIN
	FOR bus := 0 TO 7 DO
		FOR dev := 0 TO 31 DO
			id := PciRead32(bus, dev, 0, 0);
			IF id # -1 THEN
				class := PciRead32(bus, dev, 0, 08H);
				(* base class in top byte *)
				IF SYSTEM.VAL(LONGINT, SYSTEM.VAL(SET, ASH(class, -24)) * {0..7}) = 03H THEN
					bar := PciRead32(bus, dev, 0, 10H);
					(* mask off the low 4 flag bits to get the physical base *)
					RETURN SYSTEM.VAL(LONGINT, SYSTEM.VAL(SET, bar) - {0..3})
				END
			END
		END
	END;
	RETURN 0
END FindLFB;

PROCEDURE GetVal(name: ARRAY OF CHAR; default: LONGINT): LONGINT;
VAR v, p: LONGINT; s: ARRAY 16 OF CHAR;
BEGIN
	AosBoot.GetConfig(name, s);
	IF s[0] = 0X THEN v := default
	ELSE p := 0; v := AosBoot.StrToInt(p, s)
	END;
	RETURN v
END GetVal;

PROCEDURE Install*;
VAR w, h, depth, f, mem, padr, vadr, res: LONGINT;
BEGIN
	w := GetVal("DWidth", 1024); h := GetVal("DHeight", 768);
	depth := GetVal("DDepth", 32);
	IF depth = 16 THEN f := AosDisplays.color565 ELSE depth := 32; f := AosDisplays.color8888 END;

	padr := FindLFB();
	ASSERT((padr # 0) & (padr MOD 4096 = 0));

	(* Confiture Bochs DISPI registers *)
	DispiWrite(IdxEnable, Disabled);
	DispiWrite(IdxXRes, w);
	DispiWrite(IdxYRes, h);
	DispiWrite(IdxBpp, depth);
	DispiWrite(IdxVirtW, w);
	DispiWrite(IdxVirtH, h);
	DispiWrite(IdxXOff, 0);
	DispiWrite(IdxYOff, 0);
	DispiWrite(IdxEnable, Enabled + LfbEnabled);

	(* Map one extra scanline of slack.  AosDisplays.Display.Transfer's bounds
	   check (dispadr-fbadr + h*fbstride <= fbsize) is computed from the blit's
	   x-origin, so a full-height blit at x>0 over-counts by up to (width-1)*format
	   bytes.  One extra scanline (width*format >= that) keeps the check valid while
	   the mapped memory genuinely exists in VRAM. *)
	mem := w*(h+1)*f;
	mem := SYSTEM.VAL(LONGINT, SYSTEM.VAL(SET, mem + 0FFFH) - {0..11});  (* round up to page *)

	AosMemory.MapPhysical(padr, mem, vadr);
	AosBoot.Fill32(vadr, mem, 0FFH);	(* fill blue initially *)

	NEW(d);
	d.width := w; d.height := h; d.offscreen := 0;
	d.format := f; d.unit := 10000;
	d.InitFrameBuffer(vadr, mem);
	COPY("Bochs/QEMU DISPI linear framebuffer", d.desc);
	AosDisplays.registry.Add(d, res);
	ASSERT(res = 0)
END Install;
END AosDisplayVBE.
