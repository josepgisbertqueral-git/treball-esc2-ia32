# ==============================================================================
# Disposició de la pila (després de pushl %ebp; movl %esp, %ebp — 0 locals a RAM):
#
#   24(%ebp) -> rand_coords  (const int *, 5è paràmetre)
#   20(%ebp) -> pomaY        (int *, 4t paràmetre)
#   16(%ebp) -> pomaX        (int *, 3r paràmetre)
#   12(%ebp) -> len          (int, 2n paràmetre)
#    8(%ebp) -> snake        (struct snakeSegment *, 1r paràmetre, 8 B/elem)
#    4(%ebp) -> %eip retorn  (desat pel call)
#    0(%ebp) -> %ebp antic   (desat per pushl %ebp)   <-- %ebp apunta aquí
#
# Registres de la CPU (substitueixen totes les variables locals de la pila):
#   %ebx -> &snake[0]        | %edx -> &snake[nova_len] | %ecx -> punter mòbil &snake[i]
#   %eax -> punter aleatoris | %esi -> candX (poma X)   | %edi -> candY (poma Y)
# ==============================================================================

	.text
	.globl	actualitzar_poma_asm
	.type	actualitzar_poma_asm, @function
actualitzar_poma_asm:
	pushl	%ebp
	movl	%esp, %ebp
	movl	12(%ebp), %eax
	testl	%eax, %eax
	jle	.L_ret_rapida
	# Preparem la pila sense reservar variables locals i comprovem un sol cop si len <= 0

	movl	8(%ebp), %ecx
	movl	16(%ebp), %edx
	movl	(%edx), %edx
	cmpl	%edx, (%ecx)
	jne	.L_ret_rapida
	movl	20(%ebp), %edx
	movl	(%edx), %edx
	cmpl	%edx, 4(%ecx)
	jne	.L_ret_rapida
	# Guardem el punter snake a %ecx (sense perdre'l) i si el cap no toca la poma sortim directe

	pushl	%ebx
	pushl	%esi
	pushl	%edi
	# Només desem els registres protegits quan realment s'ha menjat la poma

	movl	%ecx, %ebx
	leal	(%ebx, %eax, 8), %edx
	movl	-8(%edx), %esi
	movl	-4(%edx), %edi
	movl	%esi, (%edx)
	movl	%edi, 4(%edx)
	addl	$8, %edx
	movl	24(%ebp), %eax
	# Calculem &snake[len] d'un sol cop, copiem snake[len - 1] a snake[len] i deixem el límit final a %edx

.L_bucle_while:
	movl	(%eax), %esi
	movl	4(%eax), %edi
	addl	$8, %eax
	# Llegim les dues coordenades aleatòries i avancem el punter rand_coords (+8 bytes, sense índexs)

	leal	(%esi, %esi, 4), %esi
	leal	(%esi, %esi, 4), %esi
	leal	(%edi, %edi, 4), %edi
	leal	(%edi, %edi, 4), %edi
	# Multipliquem X i Y per 25 (5 * 5) amb dues instruccions leal i les mantenim en registres (%esi i %edi)

	movl	%ebx, %ecx
.L_bucle_for:
	cmpl	%esi, (%ecx)
	jne	.L_seguent_segment
	cmpl	%edi, 4(%ecx)
	je	.L_bucle_while
	# Comprovem si el segment actual xoca amb la poma candidata; si xoca, saltem directe sense flag pomaValida

.L_seguent_segment:
	addl	$8, %ecx
	cmpl	%edx, %ecx
	jb	.L_bucle_for
	# Avancem el punter 8 bytes al següent segment del vector fins arribar al final (%edx)

	movl	16(%ebp), %ecx
	movl	%esi, (%ecx)
	movl	20(%ebp), %ecx
	movl	%edi, (%ecx)
	# Un cop sabem que la poma és vàlida, escrivim *pomaX i *pomaY a memòria un únic cop

	movl	%edx, %eax
	subl	%ebx, %eax
	shrl	$3, %eax
	popl	%edi
	popl	%esi
	popl	%ebx
.L_ret_rapida:
	popl	%ebp
	ret
	# Calculem la nova mida (bytes / 8) a %eax, restaurem els registres i retornem

	.size	actualitzar_poma_asm, .-actualitzar_poma_asm
	.section .note.GNU-stack,"",@progbits