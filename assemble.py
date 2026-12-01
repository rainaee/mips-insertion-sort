from pathlib import Path
import re
p=Path(__file__).parent
regs='zero at v0 v1 a0 a1 a2 a3 t0 t1 t2 t3 t4 t5 t6 t7 s0 s1 s2 s3 s4 s5 s6 s7 t8 t9 k0 k1 gp sp fp ra'.split()
def reg(x): return regs.index(x.removeprefix('$'))
labels={}; code=[]
for line in (p/'sort.asm').read_text().splitlines():
 line=line.split('#')[0].strip()
 if not line:continue
 if line.endswith(':'): labels[line[:-1]]=len(code)*4
 else:code.append(line)
words=[]; listing=[]
for i,line in enumerate(code):
 a=re.split(r'[\s,()]+',line.strip()); a=[v for v in a if v]; op=a[0]
 if op in ('add','sub','and','or','slt'):
  rd,rs,rt=map(reg,a[1:]); w=(rs<<21)|(rt<<16)|(rd<<11)|{'add':32,'sub':34,'and':36,'or':37,'slt':42}[op]
 elif op=='j': w=(2<<26)|(labels[a[1]]>>2)
 elif op in ('beq','bne'):
  off=(labels[a[3]]-4*i-4)//4
  assert -32768<=off<=32767
  w=({'beq':4,'bne':5}[op]<<26)|(reg(a[1])<<21)|(reg(a[2])<<16)|(off&65535)
 elif op in ('lb','lbu','sb'):
  w=({'lb':32,'lbu':36,'sb':40}[op]<<26)|(reg(a[3])<<21)|(reg(a[1])<<16)|(int(a[2],0)&65535)
 else:
  opc={'addi':8,'addiu':9,'slti':10,'andi':12,'ori':13}[op]; imm=int(a[3],0)
  assert -32768<=imm<=65535
  w=(opc<<26)|(reg(a[2])<<21)|(reg(a[1])<<16)|(imm&65535)
 words.append(f'{w:08x}'); listing.append(f'{i*4:04x}: {w:08x}  {line}')
(p/'memfile.dat').write_text('\n'.join(words)+'\n')
(p/'sort.lst').write_text('\n'.join(listing)+'\n')
print(f'Generated {len(words)} words, {len(words)*4} bytes')
