# ==============================================================================
# Disposició de la pila (després de pushl %ebp; movl %esp, %ebp; subl $16, %esp):
#
#   24(%ebp) -> rand_coords          (const int *, 5è paràmetre)
#   20(%ebp) -> pomaY                (int *, 4t paràmetre)
#   16(%ebp) -> pomaX                (int *, 3r paràmetre)
#   12(%ebp) -> len                  (int, 2n paràmetre)
#    8(%ebp) -> snake                (struct snakeSegment *, 1r paràmetre, 8 B/elem)
#    4(%ebp) -> %eip de retorn       (desat pel call)
#    0(%ebp) -> %ebp antic           (desat per pushl %ebp)   <-- %ebp apunta aquí
#   -4(%ebp) -> pomaValida           (int local a memòria RAM)
#   -8(%ebp) -> idx_rand             (int local a memòria RAM)
#  -12(%ebp) -> i                    (int local a memòria RAM, comptador del for)
#  -16(%ebp) -> [4 bytes alineament] (espai buit de padding)  <-- %esp apunta aquí
# ==============================================================================

	.file	"draw_logic.c"
	.text
	.globl	actualitzar_poma_c
	.type	actualitzar_poma_c, @function
actualitzar_poma_c:
	pushl	%ebp
	movl	%esp, %ebp
	subl	$16, %esp
	cmpl	$0, 12(%ebp)
	jg	.L2
	movl	12(%ebp), %eax
	jmp	.L3
.L2:
	movl	8(%ebp), %eax
	movl	(%eax), %edx
	movl	16(%ebp), %eax
	movl	(%eax), %eax
	cmpl	%eax, %edx
	jne	.L4
	movl	8(%ebp), %eax
	movl	4(%eax), %edx
	movl	20(%ebp), %eax
	movl	(%eax), %eax
	cmpl	%eax, %edx
	jne	.L4
	movl	12(%ebp), %eax
	addl	$536870911, %eax
	leal	0(,%eax,8), %edx
	movl	8(%ebp), %eax
	addl	%edx, %eax
	movl	12(%ebp), %edx
	leal	0(,%edx,8), %ecx
	movl	8(%ebp), %edx
	addl	%edx, %ecx
	movl	4(%eax), %edx
	movl	(%eax), %eax
	movl	%eax, (%ecx)
	movl	%edx, 4(%ecx)
	addl	$1, 12(%ebp)
	movl	$0, -4(%ebp)
	movl	$0, -8(%ebp)
	jmp	.L5
.L9:
	movl	$1, -4(%ebp)
	movl	-8(%ebp), %eax
	leal	0(,%eax,4), %edx
	movl	24(%ebp), %eax
	addl	%edx, %eax
	movl	(%eax), %edx
	movl	%edx, %eax
	sall	$2, %eax
	addl	%edx, %eax
	leal	0(,%eax,4), %edx
	addl	%eax, %edx
	movl	16(%ebp), %eax
	movl	%edx, (%eax)
	movl	-8(%ebp), %eax
	addl	$1, %eax
	leal	0(,%eax,4), %edx
	movl	24(%ebp), %eax
	addl	%edx, %eax
	movl	(%eax), %edx
	movl	%edx, %eax
	sall	$2, %eax
	addl	%edx, %eax
	leal	0(,%eax,4), %edx
	addl	%eax, %edx
	movl	20(%ebp), %eax
	movl	%edx, (%eax)
	addl	$2, -8(%ebp)
	movl	$0, -12(%ebp)
	jmp	.L6
.L8:
	movl	-12(%ebp), %eax
	leal	0(,%eax,8), %edx
	movl	8(%ebp), %eax
	addl	%edx, %eax
	movl	(%eax), %edx
	movl	16(%ebp), %eax
	movl	(%eax), %eax
	cmpl	%eax, %edx
	jne	.L7
	movl	-12(%ebp), %eax
	leal	0(,%eax,8), %edx
	movl	8(%ebp), %eax
	addl	%edx, %eax
	movl	4(%eax), %edx
	movl	20(%ebp), %eax
	movl	(%eax), %eax
	cmpl	%eax, %edx
	jne	.L7
	movl	$0, -4(%ebp)
	jmp	.L5
.L7:
	addl	$1, -12(%ebp)
.L6:
	movl	-12(%ebp), %eax
	cmpl	12(%ebp), %eax
	jl	.L8
.L5:
	cmpl	$0, -4(%ebp)
	je	.L9
.L4:
	movl	12(%ebp), %eax
.L3:
	leave
	ret
	.size	actualitzar_poma_c, .-actualitzar_poma_c
	.ident	"GCC: (Debian 12.2.0-14+deb12u1) 12.2.0"
	.section	.note.GNU-stack,"",@progbits
