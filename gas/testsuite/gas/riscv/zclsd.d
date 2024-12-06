#as: -march=rv32ima_zclsd
#source: zclsd.s
#objdump: -d -Mno-aliases

.*:[ 	]+file format .*


Disassembly of section .text:

0+000 <target>:
[ 	]+0:[ 	]+6380[ 	]+c.ld[ 	]+s0,0\(a5\)
[ 	]+2:[ 	]+6508[ 	]+c.ld[ 	]+a0,8\(a0\)
[ 	]+4:[ 	]+6990[ 	]+c.ld[ 	]+a2,16\(a1\)
[ 	]+6:[ 	]+7c78[ 	]+c.ld[ 	]+a4,248\(s0\)
[ 	]+8:[ 	]+e380[ 	]+c.sd[ 	]+s0,0\(a5\)
[ 	]+a:[ 	]+e508[ 	]+c.sd[ 	]+a0,8\(a0\)
[ 	]+c:[ 	]+e990[ 	]+c.sd[ 	]+a2,16\(a1\)
[ 	]+e:[ 	]+fc78[ 	]+c.sd[ 	]+a4,248\(s0\)
[ 	]+10:[ 	]+6122[ 	]+c.ldsp[ 	 ]+sp,8\(sp\)
[ 	]+12:[ 	]+7222[ 	]+c.ldsp[ 	 ]+tp,40\(sp\)
[ 	]+14:[ 	]+652a[ 	]+c.ldsp[ 	 ]+a0,136\(sp\)
[ 	]+16:[ 	]+7f7e[ 	]+c.ldsp[ 	 ]+t5,504\(sp\)
[ 	]+18:[ 	]+e002[ 	]+c.sdsp[ 	 ]+zero,0\(sp\)
[ 	]+1a:[ 	]+e40a[ 	]+c.sdsp[ 	 ]+sp,8\(sp\)
[ 	]+1c:[ 	]+f412[ 	]+c.sdsp[ 	 ]+tp,40\(sp\)
[ 	]+1e:[ 	]+e52a[ 	]+c.sdsp[ 	 ]+a0,136\(sp\)
[ 	]+20:[ 	]+fffa[ 	]+c.sdsp[ 	 ]+t5,504\(sp\)
