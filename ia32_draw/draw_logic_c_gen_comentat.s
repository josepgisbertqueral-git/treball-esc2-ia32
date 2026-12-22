# ==============================================================================
# Fitxer: draw_logic_c_gen_comentat.s
# Codi IA-32 EXACTE generat pel compilador (draw_logic_c_gen.s) anotat línia a
# línia amb què fa cada instrucció i els [PROBLEMES / COLLS D'AMPOLLA] que té.
#
# Mapa de la pila (%ebp) que utilitza el compilador:
#   24(%ebp) = rand_coords (const int *)
#   20(%ebp) = pomaY       (int *)
#   16(%ebp) = pomaX       (int *)
#   12(%ebp) = len         (int)
#    8(%ebp) = snake       (struct snakeSegment *)
#   -4(%ebp) = pomaValida  (local a RAM!)
#   -8(%ebp) = idx_rand    (local a RAM!)
#  -12(%ebp) = i           (comptador del for a RAM!)
# ==============================================================================

	.file	"draw_logic.c"
	.text
	.globl	actualitzar_poma_c
	.type	actualitzar_poma_c, @function
actualitzar_poma_c:
	pushl	%ebp
	movl	%esp, %ebp
	subl	$16, %esp
	# Preparem la pila i reservem 16 bytes per guardar les variables locals a memòria (millor usar registres)

	cmpl	$0, 12(%ebp)
	jg	.L2
	movl	12(%ebp), %eax
	jmp	.L3
	# Comprovem si len <= 0; si ho és, retornem len directament (llegeix 12(%ebp) dos cops seguits)

.L2:
	movl	8(%ebp), %eax
	movl	(%eax), %edx
	movl	16(%ebp), %eax
	movl	(%eax), %eax
	cmpl	%eax, %edx
	jne	.L4
	# Mirem si snake[0].x coincideix amb *pomaX; si no, saltem al final

	movl	8(%ebp), %eax
	movl	4(%eax), %edx
	movl	20(%ebp), %eax
	movl	(%eax), %eax
	cmpl	%eax, %edx
	jne	.L4
	# Tornem a carregar el punter snake (s'havia sobreescrit) per comprovar si snake[0].y == *pomaY

	movl	12(%ebp), %eax
	addl	$536870911, %eax
	leal	0(,%eax,8), %edx
	movl	8(%ebp), %eax
	addl	%edx, %eax
	# Calculem l'adreça de l'últim segment: &snake[len - 1]

	movl	12(%ebp), %edx
	leal	0(,%edx,8), %ecx
	movl	8(%ebp), %edx
	addl	%edx, %ecx
	# Recalculem des de zero l'adreça de &snake[len] (ineficient, només calia sumar 8 bytes a l'anterior)

	movl	4(%eax), %edx
	movl	(%eax), %eax
	movl	%eax, (%ecx)
	movl	%edx, 4(%ecx)
	# Fem la lectura de snake[len - 1] per als seus dos atributs i també l'escriptura a snake[len]

	addl	$1, 12(%ebp)
	movl	$0, -4(%ebp)
	movl	$0, -8(%ebp)
	jmp	.L5
	# Incrementem len i inicialitzem pomaValida = 0 i idx_rand = 0 a la pila, i saltem a la condició del while

.L9:
	movl	$1, -4(%ebp)
	movl	-8(%ebp), %eax
	leal	0(,%eax,4), %edx
	movl	24(%ebp), %eax
	addl	%edx, %eax
	movl	(%eax), %edx
	# Posem pomaValida = 1 i llegim el valor aleatori rand_coords[idx_rand]

	movl	%edx, %eax
	sall	$2, %eax
	addl	%edx, %eax
	leal	0(,%eax,4), %edx
	addl	%eax, %edx
	movl	16(%ebp), %eax
	movl	%edx, (%eax)
	# Multipliquem per 25 en 5 instruccions i escrivim *pomaX a memòria abans de saber si és vàlida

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
	# Repetim tot el càlcul d'índex i multiplicació per 25 per guardar el candidat a *pomaY

	addl	$2, -8(%ebp)
	movl	$0, -12(%ebp)
	jmp	.L6
	# Fem idx_rand += 2, inicialitzem el comptador i = 0 a la pila i anem a la condició del for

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
	# Coll d'ampolla al for: a cada volta llegeix i, snake i *pomaX de memòria per comparar snake[i].x

	movl	-12(%ebp), %eax
	leal	0(,%eax,8), %edx
	movl	8(%ebp), %eax
	addl	%edx, %eax
	movl	4(%eax), %edx
	movl	20(%ebp), %eax
	movl	(%eax), %eax
	cmpl	%eax, %edx
	jne	.L7
	# Si X coincideix, torna a calcular tota l'adreça &snake[i] des de zero per comparar snake[i].y

	movl	$0, -4(%ebp)
	jmp	.L5
	# Si hi ha col·lisió, posa pomaValida = 0 a la pila i surt del for (break)

.L7:
	addl	$1, -12(%ebp)
.L6:
	movl	-12(%ebp), %eax
	cmpl	12(%ebp), %eax
	jl	.L8
	# Suma 1 a 'i' a la pila i just a sota el torna a llegir de la pila per mirar si i < len (redundant)

.L5:
	cmpl	$0, -4(%ebp)
	je	.L9
	# Condició del while: llegeix pomaValida de la pila i si és 0 torna a .L9 a provar una altra poma

.L4:
	movl	12(%ebp), %eax
.L3:
	leave
	ret
	# Guardem len a %eax per retornar-lo, desfem la pila i sortim