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

	# --- 1. PRÒLEG I COMPROVACIÓ if (len <= 0) ---
	pushl	%ebp                    # Desa el %ebp anterior a la pila
	movl	%esp, %ebp              # Fixa %ebp com a base del marc de pila
	subl	$16, %esp               # [PROBLEMA 1] Reserva sempre 16 bytes a la pila (RAM) per a locals,
	                                # en lloc de mantenir les variables dins dels registres de la CPU
	cmpl	$0, 12(%ebp)            # Llegeix 'len' de la pila i comprova si len > 0
	jg	.L2                     # Si len > 0, salta a .L2
	movl	12(%ebp), %eax          # [PROBLEMA] Torna a llegir 'len' de la pila per segon cop seguit!
	jmp	.L3                     # Salta a la sortida

.L2:
	# --- 2. COMPROVACIÓ if (snake[0].x == *pomaX && snake[0].y == *pomaY) ---
	movl	8(%ebp), %eax           # Llegeix punter 'snake' de la pila a %eax
	movl	(%eax), %edx            # Llegeix snake[0].x a %edx
	movl	16(%ebp), %eax          # Llegeix punter 'pomaX' a %eax ([PROBLEMA] aixafa i perd el punter 'snake'!)
	movl	(%eax), %eax            # Llegeix el valor *pomaX de memòria
	cmpl	%eax, %edx              # Compara snake[0].x amb *pomaX
	jne	.L4                     # Si X no coincideix, surt cap a .L4

	movl	8(%ebp), %eax           # [PROBLEMA 2] Ha de TORNAR a llegir 'snake' de la pila perquè l'havia perdut!
	movl	4(%eax), %edx           # Llegeix snake[0].y (+4 bytes)
	movl	20(%ebp), %eax          # Llegeix punter 'pomaY' de la pila
	movl	(%eax), %eax            # Llegeix el valor *pomaY de memòria
	cmpl	%eax, %edx              # Compara snake[0].y amb *pomaY
	jne	.L4                     # Si Y no coincideix, surt cap a .L4

	# --- 3. CREIXEMENT DEL VECTOR: snake[len] = snake[len - 1]; len++; ---
	movl	12(%ebp), %eax          # Llegeix 'len' de la pila
	addl	$536870911, %eax        # Suma 0x1FFFFFFF: en multiplicar per 8 en 32 bits equival a (len - 1) * 8
	leal	0(,%eax,8), %edx        # Calcula desplaçament (len - 1) * 8
	movl	8(%ebp), %eax           # Torna a llegir 'snake' de la pila
	addl	%edx, %eax              # %eax = &snake[len - 1]

	movl	12(%ebp), %edx          # [PROBLEMA 3] TORNA a llegir 'len' i 'snake' de la pila per calcular
	leal	0(,%edx,8), %ecx        # &snake[len] des de zero, quan &snake[len] és simplement %eax + 8 bytes!
	movl	8(%ebp), %edx
	addl	%edx, %ecx              # %ecx = &snake[len]

	movl	4(%eax), %edx           # Llegeix snake[len - 1].y
	movl	(%eax), %eax            # Llegeix snake[len - 1].x
	movl	%eax, (%ecx)            # Escriu snake[len].x
	movl	%edx, 4(%ecx)           # Escriu snake[len].y
	addl	$1, 12(%ebp)            # [PROBLEMA] Fa len++ directament a la memòria de la pila

	movl	$0, -4(%ebp)            # [PROBLEMA 1] Guarda pomaValida = 0 a la memòria RAM (pila)
	movl	$0, -8(%ebp)            # [PROBLEMA 1] Guarda idx_rand = 0 a la memòria RAM (pila)
	jmp	.L5                     # Salta al final per avaluar while (!pomaValida)

.L9:
	# --- 4. BUCLE EXTERN while: GENERAR NOVA POMA (* 25) ---
	movl	$1, -4(%ebp)            # [PROBLEMA] Escriu pomaValida = 1 a la pila a cada intent

	# Càlcul de *pomaX = rand_coords[idx_rand] * 25
	movl	-8(%ebp), %eax          # [PROBLEMA] Llegeix idx_rand de la pila (en lloc d'avançar un punter)
	leal	0(,%eax,4), %edx        # Multiplica idx_rand * 4 bytes
	movl	24(%ebp), %eax          # Llegeix punter base rand_coords de la pila
	addl	%edx, %eax              # Calcula &rand_coords[idx_rand]
	movl	(%eax), %edx            # Llegeix rand_x a %edx

	movl	%edx, %eax              # [PROBLEMA 4] Gasta 5 instruccions i 2 registres per multiplicar per 25:
	sall	$2, %eax                #   rand_x * 4
	addl	%edx, %eax              #   + rand_x = rand_x * 5
	leal	0(,%eax,4), %edx        #   (rand_x * 5) * 4 = rand_x * 20
	addl	%eax, %edx              #   + (rand_x * 5) = rand_x * 25 (en ASM ho fem amb 2 'leal' en 1 registre!)

	movl	16(%ebp), %eax          # [PROBLEMA 5] Llegeix punter pomaX i ESCRIU ja el candidat a RAM (*pomaX),
	movl	%edx, (%eax)            # encara que aquesta posició xoc amb la serp i s'hagi de llençar!

	# Càlcul de *pomaY = rand_coords[idx_rand + 1] * 25
	movl	-8(%ebp), %eax          # [PROBLEMA] Torna a llegir idx_rand de la pila i repeteix les 13 instruccions!
	addl	$1, %eax
	leal	0(,%eax,4), %edx
	movl	24(%ebp), %eax
	addl	%edx, %eax
	movl	(%eax), %edx
	movl	%edx, %eax              # [PROBLEMA 4] Altres 5 instruccions per fer rand_y * 25
	sall	$2, %eax
	addl	%edx, %eax
	leal	0(,%eax,4), %edx
	addl	%eax, %edx
	movl	20(%ebp), %eax          # [PROBLEMA 5] Escriu prematurament el candidat *pomaY a la memòria RAM
	movl	%edx, (%eax)

	addl	$2, -8(%ebp)            # [PROBLEMA] Actualitza idx_rand += 2 a la pila
	movl	$0, -12(%ebp)           # [PROBLEMA] Inicialitza el comptador 'i = 0' a la memòria de la pila!
	jmp	.L6                     # Salta a comprovar la condició del bucle for

.L8:
	# --- 5. BUCLE INTERN for: EL GRAN COLL D'AMPOLLA (13-21 instr. i 9+ accessos RAM per segment!) ---
	movl	-12(%ebp), %eax         # [COLL D'AMPOLLA A] 1a lectura RAM: llegeix 'i' de la pila
	leal	0(,%eax,8), %edx        # [COLL D'AMPOLLA B] Multiplica i * 8 des de zero a cada segment
	movl	8(%ebp), %eax           # [COLL D'AMPOLLA A] 2a lectura RAM: llegeix base 'snake' de la pila
	addl	%edx, %eax              # Calcula &snake[i]
	movl	(%eax), %edx            # 3a lectura RAM: llegeix snake[i].x (aquesta és l'ÚNICA lectura necessària!)
	movl	16(%ebp), %eax          # [COLL D'AMPOLLA C] 4a lectura RAM: llegeix punter pomaX de la pila
	movl	(%eax), %eax            # [COLL D'AMPOLLA C] 5a lectura RAM: desreferencia *pomaX a cada volta!
	cmpl	%eax, %edx              # Compara snake[i].x amb *pomaX
	jne	.L7                     # Si X és diferent, salta a incrementar 'i'

	# Si X ha coincidit, comprova Y:
	movl	-12(%ebp), %eax         # [COLL D'AMPOLLA B GREU!] Ha perdut &snake[i]! Torna a llegir 'i' de la pila,
	leal	0(,%eax,8), %edx        # torna a multiplicar i * 8 i torna a llegir 'snake' de la pila per accedir
	movl	8(%ebp), %eax           # a 4(%eax) (snake[i].y), que estava just 4 bytes al costat!
	addl	%edx, %eax
	movl	4(%eax), %edx           # Llegeix snake[i].y
	movl	20(%ebp), %eax          # [COLL D'AMPOLLA C] Torna a llegir el punter pomaY i *pomaY de memòria
	movl	(%eax), %eax
	cmpl	%eax, %edx              # Compara snake[i].y amb *pomaY
	jne	.L7

	# Col·lisió detectada!
	movl	$0, -4(%ebp)            # [COLL D'AMPOLLA D] Escriu pomaValida = 0 a la pila i salta a .L5,
	jmp	.L5                     # en lloc de saltar directament a .L9 a generar una nova poma!

.L7:
	addl	$1, -12(%ebp)           # [COLL D'AMPOLLA A ABSURD!] 6a-7a operació RAM: suma 1 a 'i' a la pila...
.L6:
	movl	-12(%ebp), %eax         # ...i IMMEDIATAMENT (8a lectura RAM) torna a llegir 'i' de la pila!
	cmpl	12(%ebp), %eax          # [COLL D'AMPOLLA A] 9a lectura RAM: compara amb 'len' llegit de la pila
	jl	.L8                     # Si i < len, repeteix per al següent segment

.L5:
	# --- 6. CONDICIÓ DEL while (!pomaValida) I SORTIDA ---
	cmpl	$0, -4(%ebp)            # [COLL D'AMPOLLA D] Llegeix pomaValida de la pila (si venia de col·lisió,
	je	.L9                     # acaba d'escriure un 0 fa un instant i ara comprova si és 0!)

.L4:
	movl	12(%ebp), %eax          # Carrega 'len' de la pila a %eax per retornar-lo
.L3:
	leave                           # Desfà el marc de pila (movl %ebp, %esp + popl %ebp)
	ret                             # Retorna de la funció
	.size	actualitzar_poma_c, .-actualitzar_poma_c
	.ident	"GCC: (Debian 12.2.0-14+deb12u1) 12.2.0"
	.section	.note.GNU-stack,"",@progbits
