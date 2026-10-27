#as: -march=rv32imac
#objdump: -dr

.*:[ 	]+file format .*


Disassembly of section .text:

0+000 <.text>:
[ 	]+[0-9a-f]+:[ 	]+94c9d073[ 	]+popxret[ 	]+19
[ 	]+[0-9a-f]+:[ 	]+7d029073[ 	]+csrw[ 	]+mmisc_ctrl,t0
[ 	]+[0-9a-f]+:[ 	]+7c429073[ 	]+csrw[ 	]+msubm,t0
[ 	]+[0-9a-f]+:[ 	]+9c429073[ 	]+csrw[ 	]+ssubm,t0
[ 	]+[0-9a-f]+:[ 	]+7d529073[ 	]+csrw[ 	]+mtspcsw,t0
[ 	]+[0-9a-f]+:[ 	]+94d29073[ 	]+csrw[ 	]+stspcsw,t0
[ 	]+[0-9a-f]+:[ 	]+7e329073[ 	]+csrw[ 	]+mshadgprlvl0,t0
[ 	]+[0-9a-f]+:[ 	]+7e429073[ 	]+csrw[ 	]+mshadgprlvl1,t0
[ 	]+[0-9a-f]+:[ 	]+9e329073[ 	]+csrw[ 	]+sshadgprlvl0,t0
[ 	]+[0-9a-f]+:[ 	]+9e429073[ 	]+csrw[ 	]+sshadgprlvl1,t0
[ 	]+[0-9a-f]+:[ 	]+94b29073[ 	]+csrw[ 	]+pushssubm,t0
[ 	]+[0-9a-f]+:[ 	]+7e529073[ 	]+csrw[ 	]+meclic_ctl,t0
[ 	]+[0-9a-f]+:[ 	]+9e529073[ 	]+csrw[ 	]+seclic_ctl,t0
[ 	]+[0-9a-f]+:[ 	]+7e629073[ 	]+csrw[ 	]+mtsp,t0
[ 	]+[0-9a-f]+:[ 	]+9e629073[ 	]+csrw[ 	]+stsp,t0
