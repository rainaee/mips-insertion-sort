# CPU subset uses immediate branches/jumps (no delay slot).
# s0=array, s1=count, s2=index, s3=previous keys
addi s0, zero, 4096
addi s1, zero, 0
addi s2, zero, 0
addi s3, zero, 0
input_loop:
lbu t0, -4(zero)
sb t0, -16(zero)
lbu t1, -12(zero)
andi t2, t1, 1
andi t3, s3, 1
beq t2, zero, check_start
bne t3, zero, check_start
slti t4, s1, 256
beq t4, zero, check_start
add t4, s0, s1
sb t0, 0(t4)
addi s1, s1, 1
check_start:
andi t2, t1, 16
andi t3, s3, 16
add s3, t1, zero
beq t2, zero, input_loop
bne t3, zero, input_loop
beq s1, zero, input_loop
addi t0, zero, 1
outer:
slt t1, t0, s1
beq t1, zero, sorted
add t2, s0, t0
lb t3, 0(t2)
addi t4, t0, -1
inner:
slti t5, t4, 0
bne t5, zero, insert
add t6, s0, t4
lb t7, 0(t6)
slt t5, t3, t7
beq t5, zero, insert
sb t7, 1(t6)
addi t4, t4, -1
j inner
insert:
addi t4, t4, 1
add t6, s0, t4
sb t3, 0(t6)
addi t0, t0, 1
j outer
sorted:
addi s2, zero, 0
show:
add t0, s0, s2
lb t1, 0(t0)
sb t1, -6(zero)
addi t1, zero, 1
sb t1, -5(zero)
browse:
lbu t1, -12(zero)
andi t2, t1, 16
andi t3, s3, 16
beq t2, zero, check_left
bne t3, zero, check_left
addi t4, s1, -1
slt t5, s2, t4
beq t5, zero, remember
addi s2, s2, 1
j remember
check_left:
andi t2, t1, 8
andi t3, s3, 8
beq t2, zero, remember
bne t3, zero, remember
beq s2, zero, remember
addi s2, s2, -1
remember:
add s3, t1, zero
j show
