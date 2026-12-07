.data
    # 5 cap so trong Bang 10 (N = 25520921)
    test_pairs:
        .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25520921,   25520921
        .word -25520921,  25520921

.text
.globl main

main:
    la   $s0, test_pairs      # tro vao mang 5 cap
    li   $s1, 5               # dem 5 cap

loop_test:
    beq  $s1, $zero, exit

    lw   $s2, 0($s0)          # lay A
    lw   $s3, 4($s0)          # lay B

    # 1. multu_sw
    move $a0, $s2
    move $a1, $s3
    jal  multu_sw
    move $a0, $v1             # nua cao
    move $a1, $v0             # nua thap
    jal  print_pair

    # 2. multu (check lai vs phan cung)
    multu $s2, $s3
    mfhi $a0
    mflo $a1
    jal  print_pair

    # 3. mult_sw
    move $a0, $s2
    move $a1, $s3
    jal  mult_sw
    move $a0, $v1             # nua cao
    move $a1, $v0             # nua thap
    jal  print_pair

    # 4. mult (check lai vs phan cung)
    mult $s2, $s3
    mfhi $a0
    mflo $a1
    jal  print_pair

    addiu $s0, $s0, 8         # nhay qua cap tiep theo
    addiu $s1, $s1, -1
    j    loop_test

exit:
    # xong r thi thoat
    li   $v0, 10
    syscall

# === ham multu_sw: nhan 2 so ko dau 32bit -> 64bit ===
# vao: $a0 = so bi nhan, $a1 = so nhan
# ra: $v0 = 32 bit thap, $v1 = 32 bit cao
multu_sw:
    move $t0, $a0             # nua thap so bi nhan = $a0
    li   $t1, 0               # nua cao = 0
    move $t2, $a1             # so nhan
    li   $v0, 0               # tich thap = 0
    li   $v1, 0               # tich cao = 0
    li   $t3, 32              # lap 32 lan

multu_loop:
    beq  $t3, $zero, multu_done

    # b1: check bit cuoi so nhan = 1 thi cong them so bi nhan vao tich
    andi $t4, $t2, 1
    beq  $t4, $zero, multu_shift
    addu $v0, $v0, $t0        # cong nua thap trc
    sltu $t4, $v0, $t0        # xem co nho C ko
    addu $v1, $v1, $t1        # cong nua cao
    addu $v1, $v1, $t4        # cong them nho C neu co

multu_shift:
    # b2: dich trai so bi nhan 64 bit ($t1:$t0)
    srl  $t4, $t0, 31         # lay bit 31 cua nua thap
    sll  $t1, $t1, 1          # dich trai nua cao
    or   $t1, $t1, $t4        # nhet bit 31 vua lay vao bit 0 nua cao
    sll  $t0, $t0, 1          # dich trai nua thap

    # b3: dich phai so nhan 1 bit
    srl  $t2, $t2, 1

    addiu $t3, $t3, -1        # giam dem
    j    multu_loop

multu_done:
    jr   $ra

# --- ham mult_sw: nhan 2 so co dau bu 2 ---
mult_sw:
    addiu $sp, $sp, -8
    sw   $ra, 4($sp)
    sw   $s0, 0($sp)

    # xor 2 bit dau de biet tich am hay duong
    xor  $s0, $a0, $a1        # bit 31 = 1 la tich am nha

    # lay tri tuyet doi $a0
    bgez $a0, abs_a1
    subu $a0, $zero, $a0

abs_a1:
    # lay tri tuyet doi $a1
    bgez $a1, call_multu
    subu $a1, $zero, $a1

call_multu:
    jal  multu_sw             # goi ham nhan ko dau o tren

    # neu tich duong ($s0 >= 0) thi thoi khoi doi dau
    bgez $s0, mult_done

    # tich am thi doi dau 64 bit theo bu 2: dao bit r +1
    nor  $v0, $v0, $zero      # dao nua thap
    nor  $v1, $v1, $zero      # dao nua cao
    addiu $v0, $v0, 1         # +1 vao nua thap
    sltiu $t0, $v0, 1         # tran ve 0 thi nho 1 len nua cao
    addu $v1, $v1, $t0

mult_done:
    lw   $s0, 0($sp)
    lw   $ra, 4($sp)
    addiu $sp, $sp, 8
    jr   $ra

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