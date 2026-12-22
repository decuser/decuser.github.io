.\" This document uses the groff ms macro package, tbl, and the
.\" code-block-preprocessor (cbp) for literal code displays and spans.
.\"
.\" To generate a PDF:
.\"     cbp < settingupv6.ms | groff -t -ms -Tpdf > settingupv6.pdf
.\" Use .PP for a standalone prose paragraph or the first after
.\"   .SH, .LP elsewhere.
.\" Lists, tables, displays, and references retain their own formatting.
.device papersize=8.5i,11i
.pl 11i
.nr PO 1i
.nr LL 6.5i
.nr LT 6.5i
.ds CH
.ds CF %
.TL
SETTING UP UNIX\(emSixth Edition
.br
An OpenSIMH Laboratory for Reading Lions
.AU
Will Senn
.AI
Godley, Texas
.ND
July 2026
.PP
Ken Thompson and Dennis Ritchie's \fISetting Up UNIX\(emSixth Edition\f[] described the installation of Sixth Edition UNIX on contemporary PDP-11 hardware. Hereafter, this system is referred to as V6. This guide follows their general approach using OpenSIMH, with the narrower purpose of constructing the PDP-11/40 environment assumed by John Lions' \fIA Commentary on the UNIX Operating System\f[]. It is not a complete guide to V6 system administration, nor a guide to working through Lions' commentary. Its object is to produce a small, reproducible V6 installation containing the running kernel, complete source tree, and system documentation needed to read Lions against the system he describes. It is intended to be used with Lions' commentary and source booklet, including my updated and expanded edition of \fIUNIX Operating System Source Code Level Six\f[], which preserves Lions' source-sheet numbering while adding indexes, cross-references, and file locations for a running V6 system. Where choices are required, the guide follows the V6 distribution and selects the configuration most closely corresponding to that discussed by Lions. All of this takes place on an ordinary modern computer: OpenSIMH simulates the PDP-11/40 in software, and the operator works entirely from a terminal window on the host. Any errors or omissions are my own.
.SH
What This Guide Produces
.PP
Following this guide produces a complete, restorable laboratory for reading Lions against a running V6 system. The completed laboratory includes:
.LP
.IP \(bu
an OpenSIMH simulation of a PDP-11/40;
.IP \(bu
a V6 kernel rebuilt for the simulated machine;
.IP \(bu
the complete operating-system and program source tree;
.IP \(bu
the complete documentation filesystem;
.IP \(bu
a device configuration corresponding to the kernel, special files, and simulated peripherals;
.IP \(bu
a verified baseline archive from which the completed system can be restored; and
.IP \(bu
a working correspondence among Lions' commentary, the numbered source listing, and the files of the installed system.
.SH
System Requirements
.IP \(bu
A Unix-like host (Linux, BSD, or macOS) with a Unix shell
.IP \(bu
A C compiler
.IP \(bu
`curl`
.IP \(bu
OpenSIMH 4.x (https://opensimh.org; source at https://github.com/open-simh/simh)
.SH
License
.PP
The V6 distribution and other ancient UNIX releases are made available for personal, noncommercial use under the Caldera license (https://www.tuhs.org/Archive/Caldera-license.pdf). Obtain a copy and keep it with the laboratory materials.
.SH
The Laboratory
.PP
John Lions' \fIA Commentary on the UNIX Operating System\f[] was prepared for students studying V6 on a PDP-11/40. The original course materials circulated as two volumes: \fIUNIX Operating System Source Code Level Six\f[] and \fIA Commentary on the UNIX Operating System\f[]. They were later published together as \fILions' Commentary on UNIX 6th Edition with Source Code\f[]. Lions' laboratory comprised the PDP-11/40 and its peripheral equipment, the installed V6 system and source code, and such materials as the \fIUNIX Programmer's Manual\f[], \fIUNIX Operating System Source Code Level Six\f[], and \fIA Commentary on the UNIX Operating System\f[].
.LP
Reproducing that laboratory physically is now difficult. The PDP-11/40, controllers, disk and tape equipment, terminal, and printer together formed a substantial and expensive installation. An RK05 disk drive occupied 10.5 inches of rack space and accepted a removable cartridge containing a single 14-inch disk platter. On a PDP-11, each cartridge stored about 2.5 megabytes. A working system required several drives, together with the associated controllers, cabling, cabinets, and media. Surviving equipment is now scarce, delicate, and largely confined to museums and private collections.
.LP
The laboratory constructed here recreates that instructional setting, but its components take different forms. The PDP-11/40 and its peripheral devices are supplied by OpenSIMH. The V6 distribution tape is represented by a tape-image file, and each removable RK05 cartridge by a disk-image file. The terminal is provided by a terminal program running on the modern host computer. The \fIUNIX Programmer's Manual\f[], \fIUNIX Operating System Source Code Level Six\f[], and \fIA Commentary on the UNIX Operating System\f[] are represented by modern digital copies. This guide provides the procedure by which these parts are assembled into a working environment.
.LP
The modern host computer stands outside the reconstructed system. It stores the laboratory files, runs OpenSIMH, and provides the terminal window through which the operator controls the simulator and communicates with V6. OpenSIMH supplies the virtual PDP-11/40, its memory, controllers, and peripheral devices. V6 then runs on that virtual machine. Commands entered in the terminal may therefore be directed first to the host shell, then to OpenSIMH, and finally to the V6 shell. The changing prompts shown throughout this guide indicate which environment is receiving input.
.LP
The correspondence with Lions' laboratory is direct. Lions' system had physical RK05 drives connected through an RK11 controller; this laboratory has simulated RK05 drives connected through a simulated RK11. Lions' removable cartridges contained 14-inch platters; ours are files stored on the host. His distribution arrived on magnetic tape; ours is a tape-image file attached to a simulated TM11 controller. Paper-tape input and output and line-printer output are represented by host files. The cabinets, motors, reels, and removable media have disappeared, but the processor and device interfaces presented to V6 remain those of the original system. V6 does not know the difference.
.LP
The completed installation occupies three nearly full RK05 disk packs. The first contains the executable system, the root filesystem, and the operating-system source. The second contains the remaining program source. The third contains the manuals and other documents intended for processing with `roff` or `nroff`. The first disk alone is sufficient to boot and operate V6. Reading Lions, however, calls for access to the complete source, commands, libraries, manuals, and supporting documents. The laboratory therefore installs all three filesystems.
.SH
Preparing the Host
.PP
This section prepares the modern host for constructing the laboratory: creating a workspace, obtaining the V6 distribution tape image, and building the `enblock` and `deblock` utilities needed to present that tape to OpenSIMH.
.SH
Create a working directory
.PP
The examples in this guide use `~/retro-workarea/v6`:
.Cs
$ mkdir -p ~/retro-workarea/v6
$ cd ~/retro-workarea/v6
.Ce
.SH
Obtain the distribution tape
.PP
Download the raw V6 distribution tape image:
.Cs
$ curl -O https://www.tuhs.org/Archive/Distributions/Research/Ken_Wellsch_v6/v6.tape.gz
.Ce
.LP
Download Wolfgang Helbig's V6 fixes together with the source code for the `enblock` and `deblock` utilities:
.Cs
$ curl -O https://www.tuhs.org/Archive/Distributions/Research/Bug_Fixes/V6enb/v6enb.tar.gz
.Ce
.SH
Unpack the archives
.Cs
$ gunzip v6.tape.gz
$ tar xf v6enb.tar.gz
.Ce
.LP
The working directory should now contain the raw distribution tape image, `v6.tape`, the `v6enb` tarball, `v6enb.tar.gz`, and the extracted `v6enb` directory containing the utility source code and related files.
.SH
Build the utilities
.PP
The distribution tape is archived as a raw sequence of 512-byte tape records. OpenSIMH expects a structured tape-image format that records the length of each record and represents tape marks explicitly. The `enblock` utility converts the raw tape image into the format expected by OpenSIMH. The `deblock` utility performs the reverse conversion.
Change into the source directory and compile the utilities:
.Cs
$ cd v6enb
$ cc -std=gnu89 -Wno-implicit-function-declaration -Wno-implicit-int \
  -Wno-builtin-declaration-mismatch enblock.c -o enblock
$ cc -std=gnu89 -Wno-implicit-function-declaration -Wno-implicit-int \
  deblock.c -o deblock
.Ce
.LP
These programs use conventions accepted by older C compilers, including implicit function declarations, implicit `int` return types, and declarations that conflict with modern built-in prototypes. The `-std=gnu89` option selects a compatible C dialect, while the warning options suppress diagnostics related to those historical conventions.
.LP
Copy the resulting programs into the working directory and return to it:
.Cs
$ cp ??block ..
$ cd ..
.Ce
.SH
Prompts and Environments
.PP
Commands in this guide are entered in several environments. The `$` prompt denotes the host shell, `sim>` the OpenSIMH monitor, `=` the standalone installation program, `@` the V6 disk bootstrap, and `#` the V6 super-user shell. `CTRL+E` suspends the simulated processor and returns control to OpenSIMH. `CTRL+D` signals end-of-file to programs reading from the terminal, such as `cat`.
.SH
Preparing the Distribution Tape
.PP
Preserve the downloaded `v6.tape` file unchanged. It is the master copy from which the OpenSIMH tape image can always be recreated.
.LP
Convert the raw tape image into an OpenSIMH-formatted tape image:
.Cs
$ ./enblock < v6.tape > dist.tap
.Ce
.LP
The resulting file, `dist.tap`, is the OpenSIMH representation of the V6 distribution tape that will be attached to the simulated TM11 tape controller during the installation of V6. The `deblock` utility is not required during installation but may later be used to recover a raw tape image from an OpenSIMH-formatted tape.
.SH
Preparing the PDP-11
.PP
We will begin constructing the simulated machine with a minimal PDP-11/40 configuration consisting of a TU10 magnetic-tape drive and four RK05 disk drives. This is an installation configuration rather than the completed laboratory system; the remaining devices will be added after V6 is running.
.LP
Create an OpenSIMH initialization file for the tape bootstrap:
.Cs
$ cat > tboot.ini << "EOF"
set cpu 11/40

set tm0 locked
attach tm0 dist.tap

set rk0 en noautosize
set rk1 en noautosize
set rk2 en noautosize
set rk3 en noautosize

attach rk0 rk0
attach rk1 rk1
attach rk2 rk2
attach rk3 rk3

d cpu 100000 012700
d cpu 100002 172526
d cpu 100004 010040
d cpu 100006 012740
d cpu 100010 060003
d cpu 100012 000777

g 100000
EOF
.Ce
.LP
The initialization file selects a PDP-11/40, attaches the converted distribution tape to the first TU10 drive, creates four RK05 disk images, deposits the six-word TU10 bootstrap at address 100000, and executes it.
.LP
The tape is attached read-only:
.Cs
set tm0 locked
.Ce
.LP
This protects `dist.tap` from accidental modification.
.LP
The `noautosize` setting ensures that each newly created disk image remains configured as an RK05:
.Cs
set rk0 en noautosize
.Ce
.LP
The first three disk images will later hold the binary, source, and documentation filesystems.
.LP
The six `d cpu` commands deposit 16-bit PDP-11 words, expressed in octal, at successive memory addresses. Together they form the short TU10 bootstrap that reads the first tape record into memory at address 0. The final command begins execution at 100000.
.LP
Start OpenSIMH with the initialization file:
.Cs
$ pdp11 tboot.ini
.Ce
.LP
OpenSIMH will display output similar to:
.Cs
PDP-11 simulator Open SIMH V4.1-0 Current        git commit id: a1f57fa3
Disabling XQ
tboot.ini-4> attach tm0 dist.tap
%SIM-INFO: TM0: Tape Image 'dist.tap' scanned as SIMH format
tboot.ini-11> attach rk0 rk0
%SIM-INFO: RK0: Creating new file: rk0
tboot.ini-12> attach rk1 rk1
%SIM-INFO: RK1: Creating new file: rk1
tboot.ini-13> attach rk2 rk2
%SIM-INFO: RK2: Creating new file: rk2
tboot.ini-14> attach rk3 rk3
%SIM-INFO: RK3: Creating new file: rk3
.Ce
.LP
OpenSIMH may display the absolute path to `tboot.ini` rather than the shorter filename shown here.
.LP
The bootstrap reads the first record of the distribution tape into memory beginning at address 0. Its final instruction branches to itself, leaving the processor in a loop when the tape operation is complete.
.LP
Press `CTRL+E` to halt the processor and return to the OpenSIMH command prompt:
.Cs
Simulation stopped, PC: 100012 (BR 100012)
sim>
.Ce
.LP
The tape has advanced by one record, and the bootstrap has entered its terminating loop. The standalone installation program now resides in memory beginning at address 0, ready to copy the distribution onto disk.
.SH
Making a Disk From Tape
.PP
The standalone installation program is now loaded at address 0. It provides the utilities needed to copy the distribution from tape to disk without first booting V6.
.LP
The distribution tape contains 12,100 records of 512 bytes followed by a tape mark. Within the standalone installation program, these records are addressed by tape offset. The binary, source, and documentation filesystems begin at offsets 101, 4101, and 8101 respectively.
.LP
The following procedure assumes the TU10 tape drive and RK05 disk are configured in `tboot.ini`. Within the simulated PDP-11, `tm0` is the tape drive and `rk0` is the first RK05 drive; on the host, their contents are supplied by the files `dist.tap` and `rk0`.
.SH
Start the standalone installation program
.PP
At the OpenSIMH prompt, begin execution at address 0:
.Cs
sim> g 0
=
.Ce
.LP
The tape will rewind, and the `=` prompt indicates that the standalone installation environment is ready.
.SH
Copy the RK05 bootstrap to disk
.PP
Use `tmrk` to copy the RK05 bootstrap from tape offset 100 to disk block 0:
.Cs
=tmrk
disk offset
0
tape offset
100
count
1
.Ce
.LP
The operation should complete after a brief delay while the tape advances to offset 100 and copies one record to disk block 0.
.SH
Copy the binary filesystem to disk
.PP
Use `tmrk` again to copy 3,999 records of the binary filesystem, beginning at tape offset 101, to the disk beginning at block 1:
.Cs
=tmrk
disk offset
1
tape offset
101
count
3999
=
.Ce
.LP
This operation will take noticeably longer as the tape advances through the binary filesystem.
.LP
The first use of `tmrk` copies the RK05 bootstrap program from tape offset 100 to disk block 0. The second copies the binary filesystem from tape offsets 101 through 4099 to disk blocks 1 through 3999. Together, these operations create the bootable binary RK05 disk represented by the host file `rk0`.
.LP
The source and documentation filesystems, beginning at tape offsets 4101 and 8101 respectively, will be installed later, after V6 is running and `dd` is available.
.SH
Leave OpenSIMH
.PP
Press `CTRL+E` to halt the simulation and return to the OpenSIMH command prompt:
.Cs
Simulation stopped, PC: 137274 (TSTB @#177560)
sim>
.Ce
.LP
Then quit OpenSIMH:
.Cs
sim> q
Goodbye
.Ce
.SH
Booting V6
.PP
OpenSIMH provides built-in bootstrap routines for its simulated disk controllers. The preferred command for the RK05 is `sim> boot rk0`.
.LP
We will use the RK05 configuration assumed by Lions. Create `boot.ini`:
.Cs
$ cat > boot.ini << "EOF"
set cpu 11/40
set cpu idle
set tto 7b

set tm0 locked
attach tm0 dist.tap

set rk0 en noautosize
set rk1 en noautosize
set rk2 en noautosize
set rk3 en noautosize

attach rk0 rk0
attach rk1 rk1
attach rk2 rk2
attach rk3 rk3

attach ptr ptr.txt
attach ptp ptp.txt
attach lpt lpt.txt

dep system sr 173030
boot rk0
EOF
.Ce
.LP
This establishes the OpenSIMH hardware configuration used for the remainder of the laboratory: a PDP-11/40, four RK05 drives, a PC11 paper-tape reader and punch, an LP11 line printer, and the console terminal. The TU10 magnetic-tape drive is retained so that the remaining distribution filesystems can be installed.
.LP
`set tto 7b` sets terminal output to seven bits, as expected by V6.
.LP	
The first three RK05 drives will hold the binary, source, and documentation filesystems. The fourth is left available for additional filesystems or later experimentation.
.LP
The PC11 reader and punch are attached to the host files `ptr.txt` and `ptp.txt`. Output sent to the LP11 is written to `lpt.txt`.
.LP
The command `dep system sr 173030` initializes the PDP-11 switch register. The value 173030 is the conventional switch-register setting used when booting the distributed V6 system.
.LP
The final command `boot rk0` invokes OpenSIMH's RK05 bootstrap, which reads disk block 0 into memory and executes it.
.SH
Start OpenSIMH:
.Cs
$ pdp11 boot.ini
.Ce
.LP
Output will resemble:
.Cs
PDP-11 simulator Open SIMH V4.1-0 Current        git commit id: a1f57fa3
Disabling XQ
boot.ini-6> attach tm0 dist.tap
%SIM-INFO: TM0: Tape Image 'dist.tap' scanned as SIMH format
boot.ini-18> attach ptr ptr.txt
%SIM-INFO: PTR: creating new file
boot.ini-19> attach ptp ptp.txt
%SIM-INFO: PTP: creating new file
boot.ini-20> attach lpt lpt.txt
%SIM-INFO: LPT: creating new file
@
.Ce
.LP
Now follow the indicated dialogue, where `@` and `#` are prompts:
.Cs
@rkunix
mem = 1035
RESTRICTED RIGHTS

Use, duplication or disclosure is subject to
restrictions stated in Contract with Western
Electric Company, Inc.
#
.Ce
.LP
The `mem` message gives the memory available to user programs. The `#` is the V6 shell prompt and indicates that the system is running with superuser privileges.
.LP
Before proceeding, disable uppercase terminal mapping:
.Cs
# STTY -LCASE
.Ce
.LP
V6 is now running. The supplied `rkunix` kernel is sufficient to boot the root disk, but it is not yet configured for all of the hardware attached by OpenSIMH. In the next section the system will be reconfigured and rebuilt for the laboratory machine.
.SH
Reconfiguration
.PP
The V6 system now running is the supplied `rkunix` configuration. It is sufficient to boot the root disk, but it does not correspond exactly to the machine prepared in OpenSIMH. We will rebuild the kernel for the PDP-11/40 configuration used in this laboratory: RK05 disks, a TU10 magnetic-tape drive, a PC11 paper-tape reader and punch, an LP11 line printer, and the KL11 console terminal assumed by Lions.
.LP
Display the file `/usr/sys/run`: 
.Cs
# cat /usr/sys/run
chdir ken
cc -c -O *.c
ar r ../lib1
rm *.o
...
.Ce
.LP
This Shell file contains the commands used to recompile the system source, install the resulting objects in the system libraries, and build kernels for the RK, RP, and HP disk configurations. We will use it as a guide rather than execute it unchanged.
.LP
Change to the configuration directory, compile `mkconf`, and rename the resulting program:
.Cs
# chdir /usr/sys/conf
# cc mkconf.c
# mv a.out mkconf
.Ce
.LP
The `mkconf` program generates a kernel configuration from a list of device classes. Run it and specify the devices configured in `boot.ini`:
.Cs
# ./mkconf
rk
tm
pc
lp
done
.Ce
.LP
The RK controller supports the four RK05 disks attached as `RK0` through `RK3`. The TU10 remains attached as `TM0` for installation work. The PC11 supplies the paper-tape reader and punch, and the LP11 supplies the line printer. The KL11 console is included automatically and is therefore not entered separately.
.LP
`mkconf` creates two files:
.IP \(bu
`l.s`, containing the interrupt and trap vectors;
.IP \(bu
`c.c`, containing the block and character device-switch tables and the root and swap-device definitions.
.LP
Examine them:
.Cs
# cat l.s
/ low core

br4 = 200
br5 = 240
...

# cat c.c
/*
 */

int     (*bdevsw[])()
...
.Ce
.LP
The generated interrupt vectors should agree with the standard OpenSIMH configuration. No changes are required for the machine used here.
.LP
The PDP-11/40 machine-dependent assembly code is contained in `m40.s`. Lions discusses this file together with the trap and interrupt mechanisms represented in `l.s`. The alternative `m45.s` is used for PDP-11/45 and PDP-11/70 systems and is not required here.
.LP
The kernel is constructed from:
.TS
box tab(|);
lf(CR) l.
m40.s|PDP-11/40 machine-language assist
l.s|trap and interrupt vectors
c.c|device configuration and switch tables
../lib1|system object library
../lib2|device-driver object library
.TE
.LP
Assemble the machine-language assist and trap-vector files, compile the configuration table, and link the kernel:
.Cs
# as m40.s
# mv a.out m40.o
# cc -c c.c
# as l.s
# ld -x a.out m40.o c.o ../lib1 ../lib2
# mv a.out /unix
.Ce
.LP
The assembler places its result in `a.out`. After assembling `m40.s`, that file is therefore renamed `m40.o`. Assembling `l.s` then places its object code in a new `a.out`, which is supplied as the first input to `ld`.
.LP
Confirm that the new kernel has been installed:
.Cs
# ls -l /unix
-rwxrwxrwx  1 root    29516 Oct 10 12:34 /unix
.Ce
.LP
The exact size will vary with a different set of selected drivers.
.LP
Before booting the new kernel, force delayed filesystem output to disk:
.Cs
# sync
.Ce
.LP
At the next bootstrap prompt, it may be loaded with `@unix`
.LP
The supplied `rkunix` should be retained until the new kernel has been shown to boot successfully.
.SH
Special Files
.PP
The kernel now contains the selected device drivers, but programs access those drivers through special files in `/dev`. Initially, the directory contains:
.Cs
# ls /dev
kmem
mem
null
tty8
.Ce
.LP
`/dev/tty8` is the special file for the KL11 console. `/dev/mem` provides access to physical memory, `/dev/kmem` provides access to kernel memory, and `/dev/null` discards all data written to it.
.LP
The generated `c.c` defines the block- and character-device switch tables used by the kernel to dispatch device operations. `bdevsw` is an array whose entries are arranged in groups of four for each block-device class: open, close, strategy, and the address of the device's request queue. `cdevsw` is an array whose entries are arranged in groups of five for each character-device class: open, close, read, write, and terminal control. In both arrays, each group corresponds to one device class, and the group's zero-based position is that device's \fImajor number\f[].
.LP
An unsupported device class, or an individual operation not supplied by a configured driver, is represented by `nodev`, a stub routine that reports the device as unavailable. `nulldev`, by contrast, performs no operation.
.LP
The block-device switch table is:
.Cs
int     (*bdevsw[])()
{
        &nulldev,       &nulldev,       &rkstrategy,    &rktab, /* rk */
        &nodev,         &nodev,         &nodev,         0,      /* rp */
        &nodev,         &nodev,         &nodev,         0,      /* rf */
        &tmopen,        &tmclose,       &tmstrategy,    &tmtab, /* tm */
        &nodev,         &nodev,         &nodev,         0,      /* tc */
        &nodev,         &nodev,         &nodev,         0,      /* hs */
        &nodev,         &nodev,         &nodev,         0,      /* hp */
        &nodev,         &nodev,         &nodev,         0,      /* ht */
        0
};
.Ce
.LP
Each four-element group corresponds to one block-device class. Counting the groups from zero gives the device's block major number. Thus the RK05 occupies block major number 0 and the TU10 occupies block major number 3. The remaining entries retain their historical positions even though their operations are represented by `nodev`.
.LP
The character-device switch table is:
.Cs
int     (*cdevsw[])()
{
        &klopen,   &klclose,  &klread,   &klwrite,  &klsgtty,   /* console */
        &pcopen,   &pcclose,  &pcread,   &pcwrite,  &nodev,     /* pc */
        &lpopen,   &lpclose,  &nodev,    &lpwrite,  &nodev,     /* lp */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* dc */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* dh */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* dp */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* dj */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* dn */
        &nulldev,  &nulldev,  &mmread,   &mmwrite,  &nodev,     /* mem */
        &nulldev,  &nulldev,  &rkread,   &rkwrite,  &nodev,     /* rk */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* rf */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* rp */
        &tmopen,   &tmclose,  &tmread,   &tmwrite,  &nodev,     /* tm */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* hs */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* hp */
        &nodev,    &nodev,    &nodev,    &nodev,    &nodev,     /* ht */
        0
};
.Ce
.LP
Each five-element group corresponds to one character-device class. Again, counting the groups from zero gives the device's character major number. Thus `mem` occupies character major number 8, the raw RK05 interface occupies character major number 9, and the raw TU10 interface occupies character major number 12.
.LP
These switch tables define the major numbers recognized by the kernel. `mknod` combines these major numbers with device-specific \fIminor numbers\f[] to create special files through which programs access individual devices.
.IP \(bu
RK05 disk driver: Major number 0 identifies the RK05 driver. Minor numbers 0 through 3 select drives `rk0` through `rk3`.
.IP \(bu
TU10 tape driver: Major number 3 identifies the TU10 driver. Minor number 0 selects the first tape drive.
.IP \(bu
PC11 paper tape reader/punch: Character major number 1 identifies the PC11 paper-tape driver. Minor number 0 selects the installed reader/punch.
.IP \(bu
LP11 line printer: Character major number 2 identifies the LP11 driver. Minor number 0 selects the installed printer.
.LP
Create block special files for the four RK05 disks and the TU10 tape drive:
.Cs
# /etc/mknod /dev/rk0 b 0 0
# /etc/mknod /dev/rk1 b 0 1
# /etc/mknod /dev/rk2 b 0 2
# /etc/mknod /dev/rk3 b 0 3
# /etc/mknod /dev/mt0 b 3 0
.Ce
.LP
Create the corresponding raw character interfaces:
.Cs
# /etc/mknod /dev/rrk0 c 9 0
# /etc/mknod /dev/rrk1 c 9 1
# /etc/mknod /dev/rrk2 c 9 2
# /etc/mknod /dev/rrk3 c 9 3
# /etc/mknod /dev/rmt0 c 12 0
.Ce
.LP
The raw interfaces permit direct, unbuffered transfers between a process and the device, bypassing the block buffer cache.
.LP
Create special files for the PC11 and LP11:
.Cs
# /etc/mknod /dev/ppt c 1 0
# /etc/mknod /dev/lp0 c 2 0
.Ce
.LP
The PC11 is attached by OpenSIMH to `ptr.txt` and `ptp.txt`. Output sent to the LP11 is written to `lpt.txt`.
.LP
No additional terminal special files are required. The laboratory has only the KL11 console, already represented by `/dev/tty8`.
.LP
Set appropriate access modes:
.Cs
# chmod 640 /dev/*rk*
# chmod 640 /dev/*mt*
# chmod 640 /dev/*ppt*
# chmod 640 /dev/*lp*
.Ce
.LP
Examine the resulting directory:
.Cs
# ls -l /dev
total 0
crw-rw-r--  1 bin     8,  1 May 13 20:01 kmem
crw-r-----  1 root    2,  0 Oct 10 12:39 lp0
crw-rw-r--  1 bin     8,  0 May 13 20:01 mem
brw-r-----  1 root    3,  0 Oct 10 12:38 mt0
crw-rw-rw-  1 bin     8,  2 May 13 20:01 null
crw-r-----  1 root    1,  0 Oct 10 12:38 ppt
brw-r-----  1 root    0,  0 Oct 10 12:38 rk0
brw-r-----  1 root    0,  1 Oct 10 12:38 rk1
brw-r-----  1 root    0,  2 Oct 10 12:38 rk2
brw-r-----  1 root    0,  3 Oct 10 12:38 rk3
crw-r-----  1 root   12,  0 Oct 10 12:38 rmt0
crw-r-----  1 root    9,  0 Oct 10 12:38 rrk0
crw-r-----  1 root    9,  1 Oct 10 12:38 rrk1
crw-r-----  1 root    9,  2 Oct 10 12:38 rrk2
crw-r-----  1 root    9,  3 Oct 10 12:38 rrk3
crw--w--w-  1 root    0,  0 Oct 10 12:39 tty8
#
.Ce
.LP
The newly created entries show the expected major and minor device numbers in the fifth and sixth columns.
.LP
The simulated hardware, kernel configuration, and special files now agree: a PDP-11/40 with four RK05 drives, a KL11 console, a PC11 paper-tape reader/punch, an LP11 line printer, and a TU10 magnetic-tape drive used for software distribution.
.SH
Installing the Remaining Filesystems
.PP
The root disk contains only the root filesystem and operating system. The source code and documentation remain on the distribution tape. Copy these onto the second and third RK05 disks.
.LP
Use `dd` with the raw character interfaces to copy the source and documentation filesystem images directly from the tape:
.Cs
# dd if=/dev/rmt0 of=/dev/rrk1 count=4000 skip=4100
4000+0 records in
4000+0 records out

# dd if=/dev/rmt0 of=/dev/rrk2 count=4000 skip=8100
4000+0 records in
4000+0 records out
.Ce
.LP
Create a mount point for the documentation filesystem:
.Cs
# mkdir /usr/doc
.Ce
.LP
Mount the source and documentation filesystems:
.Cs
# /etc/mount /dev/rk1 /usr/source
# /etc/mount /dev/rk2 /usr/doc
.Ce
.LP
Verify that both have been mounted successfully:
.Cs
# ls /usr/source
as
c
cref
fort
iolib
m6
mdec
rat
run
s1
s2
s3
s4
s5
s7
salloc
sno
tmg
yacc

# ls /usr/doc
as
bc
beg
c
ctut
ed
hel
iolib
iosys
man
rat
secur
start
unix
yacc
.Ce
.LP
Arrange for the filesystems to be mounted automatically during startup by appending the following lines to `/etc/rc`. After entering the second line, press `CTRL+D` at the beginning of a new line to signal end-of-file and return to the shell:
.Cs
# cat >> /etc/rc
/etc/mount /dev/rk1 /usr/source
/etc/mount /dev/rk2 /usr/doc
^D
.Ce
.SH
Updating `df`
.PP
The distributed `df` command is configured for the original installation's default disks. Modify its device list to report the four RK05 drives used by the laboratory.
.LP
Change to the source directory:
.Cs
# chdir /usr/source/s1
.Ce
.LP
Edit `df.c` using `ed`.
.LP
The standard editor supplied with V6 is `ed`, a line-oriented editor. Commands operate on numbered lines rather than on a visual display. A leading line number specifies the line on which the command acts, so `5p` prints line 5 and `5d` deletes it. A line number by itself makes that line current, `i` enters insert mode before the current line, a single period (`.`) ends insertion, `w` writes the file, and `q` quits. The line numbers in the following session assume the unmodified distribution source.
.LP
The following transcript shows only the commands entered; `ed` responses, including the initial and written byte counts and the output of commands such as `5p` are omitted.
.Cs
# ed df.c
5p
5d
4i
"/dev/rk0",
"/dev/rk1",
.
7i
"/dev/rk3",
.
.Ce
.LP
To examine the edited array, print lines 1 through 9:
.Cs
1,9p
char    *dargv[]
{
        0,
"/dev/rk0",
"/dev/rk1",
        "/dev/rk2",
"/dev/rk3",
        0
};
.Ce
.LP
The inserted lines appear flush left while the original lines retain their tabs: `ed` inserts text exactly as typed. The difference is cosmetic and does not affect compilation.
.LP
Write the modified file and quit:
.Cs
w
q
.Ce
.LP
Compile and test the revised program:
.Cs
# cc df.c
# ./a.out
/dev/rk0 995
/dev/rk1 935
/dev/rk2 1691
/dev/rk3 bad free count
0
.Ce
.LP
The first three entries show the number of free blocks on the root, source, and documentation filesystems. The fourth RK05 has not yet been initialized as a filesystem, so its superblock does not contain a valid free-block list. `df` therefore reports `bad free count`; the following `0` is the number of free blocks counted before the check failed.
.LP
Install it:
.Cs
# cp a.out /bin/df
.Ce
.LP
Verify the installed command:
.Cs
# df
/dev/rk0 993
/dev/rk1 935
/dev/rk2 1691
/dev/rk3 bad free count
0
.Ce
.LP
The root filesystem now reports two fewer free blocks because compiling and installing the revised command consumed additional disk space.
.SH
Verifying the Filesystems
.PP
Verify the integrity of the three installed filesystems. The fourth RK05 (`rk3`) is intentionally omitted because it has not yet been initialized with a filesystem. `icheck` and `dcheck` operate on the raw character interfaces (`rrk0`–`rrk2`) rather than the block devices (`rk0`–`rk2`) so that they examine the disk directly, bypassing the block buffer cache.
.Cs
# icheck /dev/rrk0
/dev/rrk0:
spcl      16
files    294
large     96
direc     25
indir     96
used    2920
free     993
# dcheck /dev/rrk0
/dev/rrk0:
# icheck /dev/rrk1
/dev/rrk1:
spcl       0
files    596
large     98
direc     34
indir     98
used    2978
free     935
# dcheck /dev/rrk1
/dev/rrk1:
# icheck /dev/rrk2
/dev/rrk2:
spcl       0
files    337
large     69
direc     25
indir     69
used    2222
free    1691
# dcheck /dev/rrk2
/dev/rrk2:
# 
.Ce
.LP
`icheck` reports filesystem statistics and should report no duplicate blocks, bad blocks, or free-list errors. Its free-block counts should agree with those reported by `df`. `dcheck` should print only the device name. Any additional output indicates a directory or link-count inconsistency.
.LP
Flush all pending filesystem updates:
.Cs
# sync
# sync
# sync
.Ce
.LP
Return to the OpenSIMH monitor and exit:
.Cs
CTRL+E
sim> q
Goodbye
.Ce
.SH
Operating the Completed Laboratory
.PP
The laboratory is now assembled: the configured kernel, source tree, documentation, and simulated devices are in place. Normal use begins by starting OpenSIMH, booting the installed kernel, and entering V6 as `root`.
.LP
During installation, `boot.ini` was configured for single-user startup and attached the distribution tape. Restore normal operation by editing the file in the editor of your choice (`vi`), commenting out these installation settings: add a semicolon (`;`) at the beginning of each line:
.Cs
...
;set tm0 locked
;attach tm0 dist.tap
...
;dep system sr 173030
...
.Ce
.LP
Save the file, then start the simulator.
.Cs
$ pdp11 boot.ini
@
.Ce
.LP
Load the V6 kernel:
.Cs
@unix
.Ce
.LP
When the login prompt appears, log in as `root`. The distributed system has no password for the `root` account. No additional user accounts or civil-time configuration are required for this laboratory. The kernel's clock, user-identification, protection, and accounting mechanisms are present, but their site-administration procedures lie outside the purpose of this guide.
.Cs
login: root
#
.Ce
.LP
Disable carriage return and line feed delays for more responsive terminal output:
.Cs
# stty cr0 nl0
.Ce
.LP
The laboratory is now fully installed. The root disk, source tree, and documentation are available, providing the PDP-11/40 environment assumed by John Lions in \fIA Commentary on the UNIX Operating System\f[].
.LP
Return to the OpenSIMH monitor and exit:
.Cs
CTRL+E
sim> q
Goodbye
.Ce
.SH
Backing Up the Completed System
.PP
At this point the installation is complete. Before experimenting with the system, create a backup of the working disk images. Restoring these files is much faster than repeating the installation procedure.
.LP
Create a directory to hold the baseline system:
.Cs
$ mkdir baseline-v6
$ cp boot.ini baseline-v6/
$ cp rk? baseline-v6/
.Ce
.LP
Archive the directory:
.Cs
$ tar cvzf baseline-v6.tar.gz baseline-v6
.Ce
.LP
You may then remove the temporary directory:
.Cs
$ rm -rf baseline-v6
.Ce
.LP
To restore the baseline system later:
.Cs
$ tar xvzf baseline-v6.tar.gz
$ cd baseline-v6
$ pdp11 boot.ini
.Ce
.LP
OpenSIMH may create new paper-tape and line-printer output files when it starts:
.Cs
%SIM-INFO: PTR: creating new file
%SIM-INFO: PTP: creating new file
%SIM-INFO: LPT: creating new file
.Ce
.LP
The restored system should then boot normally and reproduce the completed laboratory:
.Cs
@unix

login: root
# ls /usr/source
…
# stty cr0 nl0
# ls /usr/doc
...
# df
/dev/rk0 994
/dev/rk1 935
/dev/rk2 1691
/dev/rk3 bad free count
0
.Ce
.LP
The root filesystem reports one more free block than at backup time, a result of startup housekeeping performed by `/etc/rc`.
.LP
Return to the OpenSIMH monitor and exit:
.Cs
CTRL+E
sim> q
Goodbye
.Ce
.LP
If you followed this procedure exactly, the extracted `baseline-v6` directory is now inside the working `v6` directory. After verifying the restored system, it is safe to remove the extracted copy and continue working with the original installation:
.Cs
$ cd ~/retro-workarea/v6
$ rm -rf baseline-v6
.Ce
.LP
Congratulations. You now have a complete and restorable V6 laboratory for reading Lions' \fIA Commentary on the UNIX Operating System\f[].
.SH
Concluding Remarks
.PP
You now have this manual, Lions' commentary, the source listing, the system manuals, the configured kernel, and the running machine available together. The PDP-11/40 selection determines the machine-dependent code in `m40.s`; the attached devices determine the configuration represented in `c.c` and `l.s`; and the resulting `/unix` is the kernel executing while you read Lions' account of it. From this point you may study the kernel, rebuild individual commands, experiment with the source, or restore the baseline system whenever you wish to return to a known starting point. The files of the numbered listing are those installed under `/usr/sys`: sheet 15's `main.c` is `/usr/sys/ken/main.c`.
.LP
This laboratory intentionally omits user administration, mail, networking, routine peripheral use, and broader system customization. Those belong to operating a V6 installation; this guide is concerned only with constructing the environment required to read, modify, and rebuild the system discussed by Lions.
.LP
Good hunting.
.SH
References
.PP
.in +4n
.ti -4n
Lions, J. (1977). \fICommentary on the UNIX Operating System, with Source Code\f[]. Peer-to-Peer Communications.
.LP
.in +4n
.ti -4n
Thompson, K., & Ritchie, D. M. (1975). \fISetting Up UNIX\(emSixth Edition\f[]. Bell Laboratories.
.LP
.in +4n
.ti -4n
Ritchie, D. M., & Thompson, K. (1974). \fIThe UNIX time-sharing system\f[]. \fICommunications of the ACM\f[], 17(7), 365\-375.
.LP
.in +4n
.ti -4n
Senn, W. (2022). \fIUNIX Operating System Source Code Level Six\f[] (Rev. 1.4; adapted from J. Lions' 1977 source booklet). https://decuser.github.io/assets/pdf/unix/lions-v6-source-code-letter-v1.4.pdf
.LP
.in +4n
.ti -4n
\fIUNIX Programmer's Manual: Sixth Edition\f[]. (1975). Bell Laboratories.
.SH
Software and Archives
.IP \(bu
OpenSIMH PDP-11 Simulator - https://opensimh.org/
.IP \(bu
The Unix Heritage Society (TUHS) Archives - https://www.tuhs.org/
.SH
Laboratory Materials
.IP \(bu
V6 distribution tape (`v6.tape`)
.IP \(bu
Wolfgang Helbig's V6 fixes (`v6enb`)
.IP \(bu
OpenSIMH 4.x
.IP \(bu
John Lions' \fICommentary\f[]
.IP \(bu
\fIUNIX Operating System Source Code Level Six\f[], updated and expanded edition (rev. 1.4)
