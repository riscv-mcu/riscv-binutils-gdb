#as: -march=rv32i
#source: svinval.s
#objdump: -d

.*:[ 	]+file format .*


Disassembly of section .text:

0+000 <.text>:
[ 	]+0:[ 	]+16b50073[ 	]+sinval.vma[ 	]+a0,a1
[ 	]+4:[ 	]+18050073[ 	]+sfence.w.inval[ 	]+a0
[ 	]+8:[ 	]+18150073[ 	]+sfence.inval.ir[ 	]+a0
[ 	]+c:[ 	]+36b50073[ 	]+hinval.vvma[ 	]+a0,a1
[ 	]+10:[ 	]+76b50073[ 	]+hinval.gvma[ 	]+a0,a1