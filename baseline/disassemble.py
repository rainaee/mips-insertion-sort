from pathlib import Path
from collections import Counter
p=Path(__file__).parent
words=[int(x,16) for x in (p/'memfile.dat').read_text().split()]
r=['zero','at','v0','v1','a0','a1','a2','a3','t0','t1','t2','t3','t4','t5','t6','t7','s0','s1','s2','s3','s4','s5','s6','s7','t8','t9','k0','k1','gp','sp','fp','ra']
counts=Counter(); lines=[]
for i,w in enumerate(words):
 op=w>>26; rs=(w>>21)&31; rt=(w>>16)&31; rd=(w>>11)&31; sh=(w>>6)&31; fn=w&63; imm=w&65535; si=imm-65536 if imm&32768 else imm; pc=i*4
 if op==0:
  name={0:'sll',8:'jr',32:'add',34:'sub',36:'and',37:'or',42:'slt'}.get(fn,'unknown')
  arg=f'${r[rd]}, ${r[rs]}, ${r[rt]}'
  if fn==0: arg=f'${r[rd]}, ${r[rt]}, {sh}'
  if fn==8: arg=f'${r[rs]}'
 elif op in (2,3): name={2:'j',3:'jal'}[op]; arg=f'0x{(w&0x3ffffff)*4:04x}'
 elif op in (4,5,6):
  name={4:'beq',5:'bne',6:'blez'}[op]; arg=f'${r[rs]}, ${r[rt]}, 0x{pc+4+si*4:04x}'
 elif op in (8,9,10,12,13):
  name={8:'addi',9:'addiu',10:'slti',12:'andi',13:'ori'}[op]; arg=f'${r[rt]}, ${r[rs]}, {si if op in (8,9,10) else imm}'
 elif op in (35,36,40,43):
  name={35:'lw',36:'lbu',40:'sb',43:'sw'}[op]; arg=f'${r[rt]}, {si}(${r[rs]})'
 else: name='data/unknown';arg=''
 if pc<0x188: counts[name]+=1
 lines.append(f'{pc:04x}: {w:08x}  {name:12} {arg}')
(p/'disassembly.txt').write_text('\n'.join(lines)+'\n\nCode instruction counts: '+str(counts),encoding='utf-8')
