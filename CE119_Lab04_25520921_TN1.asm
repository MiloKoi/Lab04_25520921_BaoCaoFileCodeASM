.data
    pairs: .word 0x7FFFFFFF, 0x00000001
           .word 0xFFFFFFFF, 0x00000001
           .word 0x80000000, 0x80000000
           .word 0x00000001, 0x00000002
           .word 0xFFFFFFF0, 0x00000020

.text
.globl main

main:
    la   $s0, pairs         # Con tro duyet mang
    li   $s1, 5             # So luong cap can kiem tra

loop:
    beq  $s1, $zero, exit   # Het 5 cap thi ket thuc
    
    lw   $a0, 0($s0)        # Nap A vao $a0
    lw   $a1, 4($s0)        # Nap B vao $a1
    jal  add_flags          # Goi thu tuc tinh tong va ma co
    
    move $a0, $v0           # Chuyen tong 32 bit vao $a0 de in
    move $a1, $v1           # Chuyen ma co (C + 2V) vao $a1 de in
    jal  print_pair         # In ket qua
    
    addiu $s0, $s0, 8       # Chuyen sang cap tiep theo (2 word = 8 byte)
    addiu $s1, $s1, -1      # Giam bien dem
    j    loop

exit:
    li   $v0, 10
    syscall

#----------------------------------------------------------------------
# add_flags: tinh tong 32 bit va ma co (C + 2V)
#   vao: $a0 = A, $a1 = B
#   ra : $v0 = A + B, $v1 = C + 2V
#   rang buoc: 9 lenh, khong re nhanh, khong dung add/addi/sub
#----------------------------------------------------------------------
add_flags:
    addu $v0, $a0, $a1      # 1. $v0 = S = A + B (khong bay tran)
    sltu $v1, $v0, $a0      # 2. $v1 = C (1 neu S < A khong dau, nguoc lai 0)
    xor  $t0, $a0, $v0      # 3. Bit 31 = 1 neu A va S khac  dau
    xor  $t1, $a1, $v0      # 4. Bit 31 = 1 neu B va S khac dau
    and  $t0, $t0, $t1      # 5. Bit 31 = 1 khi va chi khi tran so co dau (V = 1)
    srl  $t0, $t0, 31       # 6. Dich bit  31 ve bit 0 -> $t0 = V (0 hoac 1)
    sll  $t0, $t0, 1        # 7. Nhan doi -> $t0 = 2V (0 hoac 2)
    or   $v1, $v1, $t0      # 8. $v1 = C | 2V = C + 2V
    jr   $ra                # 9. Tro ve ham goi

#----------------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------------
print_pair:
    move $t9, $a1
    li   $v0, 34            # in so nguyen dang hex
    syscall
    li   $a0, 32            # dau cach
    li   $v0, 11
    syscall
    move $a0, $t9
    li   $v0, 34
    syscall
    li   $a0, 10            # xuong dong
    li   $v0, 11
    syscall
    jr   $ra