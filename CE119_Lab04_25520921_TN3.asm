.data
    div_pairs:
        .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25520921, 10
        .word 12345, 0

    utoa_vals:
        .word 0, 7, 10, 4294967295, 25520921, 1000000001

    buf:
    	.space 16

.text
.globl main

main:
    # Kiem thu divu_sw vs divu
    la   $s0, div_pairs
    li   $s1, 5

loop_div:
    beq  $s1, $zero, start_utoa
    lw   $s2, 0($s0)          # A
    lw   $s3, 4($s0)          # B

    # 1. divu_sw
    move $a0, $s2
    move $a1, $s3
    jal  divu_sw
    move $a0, $v0             # thuong
    move $a1, $v1             # so du
    jal  print_pair

    # 2. divu phan cung
    divu $s2, $s3
    mflo $a0                  # thuong
    mfhi $a1                  # so du
    jal  print_pair

    addiu $s0, $s0, 8
    addiu $s1, $s1, -1
    j    loop_div

    # Kiem thu utoa
start_utoa:
    la   $s0, utoa_vals
    li   $s1, 6

loop_utoa:
    beq  $s1, $zero, exit
    lw   $s2, 0($s0)          # gia tri can doi

    move $a0, $s2
    la   $a1, buf
    jal  utoa                 # doi sang chuoi trong buf

    # In chuoi do utoa tao
    la   $a0, buf
    li   $v0, 4
    syscall

    # In dau '/'
    li   $a0, 47
    li   $v0, 11
    syscall

    # In lai gia tri khong dau bang syscall 36
    move $a0, $s2
    li   $v0, 36
    syscall

    # Xuong dong
    li   $a0, 10
    li   $v0, 11
    syscall

    addiu $s0, $s0, 4
    addiu $s1, $s1, -1
    j    loop_utoa

exit:
    li   $v0, 10
    syscall

# ==========================================================
# divu_sw: chia 2 so khong dau 32-bit ($a0 / $a1) -> 33 buoc
# Ra: $v0 = thuong, $v1 = so du
# ==========================================================
divu_sw:
    bne  $a1, $zero, divu_init
    li   $v0, 0xFFFFFFFF
    move $v1, $a0
    jr   $ra

divu_init:
    li   $v0, 0               # Thuong = 0
    move $t0, $a0             # So du (nua thap) = so bi chia
    li   $v1, 0               # So du (nua cao) = 0
    move $t1, $a1             # So chia (nua cao) = so chia
    li   $t2, 0               # So chia (nua thap) = 0
    li   $t3, 33              # 33 buoc

divu_loop:
    beq  $t3, $zero, divu_done

    # Kiem tra So chia ($t1:$t2) <= So du ($v1:$t0)
    sltu $t4, $v1, $t1
    bne  $t4, $zero, divu_lt
    bne  $v1, $t1, divu_ge
    sltu $t4, $t0, $t2
    bne  $t4, $zero, divu_lt

divu_ge:
    # So du = So du - So chia (64-bit)
    sltu $t4, $t0, $t2
    subu $t0, $t0, $t2
    subu $v1, $v1, $t1
    subu $v1, $v1, $t4
    # Dich trai Thuong, dat bit 0 = 1
    sll  $v0, $v0, 1
    ori  $v0, $v0, 1
    j    divu_shift

divu_lt:
    # Chi dich trai Thuong
    sll  $v0, $v0, 1

divu_shift:
    # Dich phai So chia 64-bit 1 bit
    sll  $t4, $t1, 31
    srl  $t2, $t2, 1
    or   $t2, $t2, $t4
    srl  $t1, $t1, 1

    addiu $t3, $t3, -1
    j    divu_loop

divu_done:
    move $v1, $t0             # Lay 32 bit thap cua So du
    jr   $ra

# ==========================================================
# utoa: doi so khong dau $a0 sang chuoi thap phan tai $a1
# ==========================================================
utoa:
    addiu $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $s1, 4($sp)
    sw   $s2, 0($sp)

    move $s0, $a0
    move $s1, $a1
    li   $s2, 0

    bne  $s0, $zero, utoa_loop
    li   $t0, 48              # '0'
    sb   $t0, 0($s1)
    sb   $zero, 1($s1)
    li   $v0, 1
    j    utoa_ret

utoa_loop:
    beq  $s0, $zero, utoa_rev
    move $a0, $s0
    li   $a1, 10
    jal  divu_sw
    move $s0, $v0
    addiu $v1, $v1, 48
    addu $t0, $s1, $s2
    sb   $v1, 0($t0)
    addiu $s2, $s2, 1
    j    utoa_loop

utoa_rev:
    addu $t0, $s1, $s2
    sb   $zero, 0($t0)
    move $a0, $s1
    li   $a1, 0
    addiu $a2, $s2, -1
    jal  rev_range
    move $v0, $s2

utoa_ret:
    lw   $s2, 0($sp)
    lw   $s1, 4($sp)
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addiu $sp, $sp, 16
    jr   $ra

# ==========================================================
# utoa_hw: ban sao cua utoa, dung lenh phan cung divu
# ==========================================================
utoa_hw:
    addiu $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $s1, 4($sp)
    sw   $s2, 0($sp)

    move $s0, $a0
    move $s1, $a1
    li   $s2, 0

    bne  $s0, $zero, utoahw_loop
    li   $t0, 48
    sb   $t0, 0($s1)
    sb   $zero, 1($s1)
    li   $v0, 1
    j    utoahw_ret

utoahw_loop:
    beq  $s0, $zero, utoahw_rev
    li   $t1, 10
    divu $s0, $t1
    mflo $s0
    mfhi $v1
    addiu $v1, $v1, 48
    addu $t0, $s1, $s2
    sb   $v1, 0($t0)
    addiu $s2, $s2, 1
    j    utoahw_loop

utoahw_rev:
    addu $t0, $s1, $s2
    sb   $zero, 0($t0)
    move $a0, $s1
    li   $a1, 0
    addiu $a2, $s2, -1
    jal  rev_range
    move $v0, $s2

utoahw_ret:
    lw   $s2, 0($sp)
    lw   $s1, 4($sp)
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addiu $sp, $sp, 16
    jr   $ra

# ==========================================================
# rev_range: dao chuoi trong doan [l, r] ($a0=addr, $a1=l, $a2=r)
# ==========================================================
rev_range:
    addu $t0, $a0, $a1
    addu $t1, $a0, $a2
rev_loop:
    bge  $t0, $t1, rev_done
    lbu  $t2, 0($t0)
    lbu  $t3, 0($t1)
    sb   $t3, 0($t0)
    sb   $t2, 0($t1)
    addiu $t0, $t0, 1
    addiu $t1, $t1, -1
    j    rev_loop
rev_done:
    jr   $ra

# ==========================================================
# print_pair (cap san)
# ==========================================================
print_pair:
    move $t9, $a1
    li   $v0, 34
    syscall
    li   $a0, 32
    li   $v0, 11
    syscall
    move $a0, $t9
    li   $v0, 34
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall
    jr   $ra