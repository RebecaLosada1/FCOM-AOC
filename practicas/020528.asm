# // User: L511@95.123.236.155 
# // ExecutionRequest[P:'pracfinal.asm',P:1,T:1,args:'0#+56.5',q:'lb_libFX'] 
# // Nov 28 2025 17:50:56
.data

.text
atofx:
    # Guardar en la pila
    addi $sp, $sp, -32
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)
    sw $s4, 20($sp)
    sw $s5, 24($sp)

    move $s0, $a0     # Puntero cadena
    move $s5, $a1     # Puntero struct salida

    li $s1, 0         # Signo por defecto positivo
    li $s2, 0         # Resultado
    li $s3, 0         # Parte entera
    li $s4, 0         # Parte fraccionaria

    lb $t0, 0($s0)
    li $t2, '+'
    li $t3, '-'
    beqz $t0, error_formato_atofx
    beq $t0, $t2, positivo_atofx   
    beq $t0, $t3, negativo_atofx   
    
    j error_formato_atofx

	positivo_atofx:
    		li $s1, 0
    		addi $s0, $s0, 1
    		j check_digitos_inicio

	negativo_atofx:
    		li $s1, 1
    		addi $s0, $s0, 1

	check_digitos_inicio:
    		lb $t0, 0($s0)
    		li $t2, '.'
    		li $t3, '0'
    		li $t4, '9'
    		beq $t0, $t2, procesar_punto_sin_entero

    		blt $t0, $t3, error_formato_atofx
    		bgt $t0, $t4, error_formato_atofx

    		# Parte Entera
    		# ya está arriba la línea lb $t0, 0($s0)
    		li $t1, '0'
    		bne $t0, $t1, lectura_entero_normal
    	
    		lb $t1, 1($s0)
		# ya esta arriba li $t2, '.'
    		beq $t1, $t2, caso_cero_punto
    		j lectura_entero_normal

	caso_cero_punto:
    		li $s3, 0
    		addi $s0, $s0, 2       # Saltar "0."
    		j procesar_fraccion

	lectura_entero_normal:
		li $t9, 4 #hemos movido esta linea aqui
    		move $a0, $s0
    		jal atoi
    
    		#arriba
    		ble $v1, $t9, comprobar_atoi_error
    
    		move $s3, $v0
    		move $s0, $v1

    		srl $t0, $s3, 28
    		bnez $t0, error_overflow_atofx

    		sll $s3, $s3, 4
    
    		lb $t0, 0($s0)
    		li $t1, '.'
    		bne $t0, $t1, fin_calculo_sin_fraccion
    
    		addi $s0, $s0, 1       # Saltar punto
    		j procesar_fraccion

	comprobar_atoi_error:
    		li $t9, 2
    		beq $v1, $t9, error_overflow_atofx
    		j error_formato_atofx
    
	procesar_punto_sin_entero:
    		li $s3, 0
    		addi $s0, $s0, 1       # Saltar punto

	procesar_fraccion:
    		lb $t0, 0($s0)
    		li $t1, 0
    
    		#Si termina justo después del punto, es ERROR de formato
    		beqz $t0, error_formato_atofx 
    
    		# Si hay caracteres, deben ser dígitos
    		blt $t0, $t1, error_formato_atofx
    		li $t1, '9'
    		bgt $t0, $t1, error_formato_atofx

    		# Leer fracción con atoi
    		
    		li $t9, 4 #hemos subido esta linea arriba para evitar riesgo de datos
    		move $a0, $s0
    		jal atoi
    		ble $v1, $t9, check_frac_error
    		
    		sub $t8, $v1, $s0   #cambiado estas dos lineas de orden
   		move $s4, $v0       #esta
    		move $s0, $v1       

    		# Si atoi no leyó nada (aunque ya filtramos antes), error
    		beqz $t8, error_formato_atofx 

    		#Ajuste de decimales
    		#$t9 sigue teniendo valor 4
    		ble $t8, $t9, seleccion_denominador

	bucle_truncar:
    		li $t7, 10
    		addi $t8, $t8, -1 #la he subido dos lineas
    		div $s4, $t7
    		mflo $s4 
    		bgt $t8, $t9, bucle_truncar

	seleccion_denominador:
    		li $t0, 10
    		beq $t8, 1, calculo_final_frac
    		li $t0, 100
    		beq $t8, 2, calculo_final_frac
    		li $t0, 1000
    		beq $t8, 3, calculo_final_frac
    		li $t0, 10000
    		j calculo_final_frac
    
	check_frac_error:
    		# Si atoi devolvio error, es formato invalido
    		j error_formato_atofx
   
	calculo_final_frac:
    		li $t1, 16
    		mult $s4, $t1
    		mflo $s4
    		div $s4, $t0
    		mflo $s4
    
    		j combinar_resultados

	fin_fraccion_cero:
    		# Esta etiqueta ya casi no se usa porque forzamos error si es 0 longitud,
    		# pero la dejamos por seguridad de saltos antiguos.
    		li $s4, 0
    		j combinar_resultados

	fin_calculo_sin_fraccion:
    		li $s4, 0

	combinar_resultados:
    		or $s2, $s3, $s4

    		sw $s1, 0($s5)
    		sw $s2, 4($s5)
    		li $v0, 0
    		j atofx_exit

	error_formato_atofx:
    		li $v0, 1
    		j atofx_exit

	error_overflow_atofx:
    		li $v0, 2

	atofx_exit:
    		move $v1, $s0
    		lw $ra, 0($sp)
    		lw $s0, 4($sp)
    		lw $s1, 8($sp)
    		lw $s2, 12($sp)
    		lw $s3, 16($sp)
    		lw $s4, 20($sp)
    		lw $s5, 24($sp)
    		addi $sp, $sp, 32
    		jr $ra
fxtoa:
    # 1. Guardar en la pila (lo estrictamente necesario)
    # Necesitamos preservar $ra, $s0 (puntero string) y $s1 (fracción)
    # porque 'jal itoa' podría sobrescribir los temporales.
    addi $sp, $sp, -12
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)

    # Inicialización de registros preservados
    move $s0, $a1           # $s0 = puntero a cadena (lo necesitamos seguro)
    
    # Cargar datos de la estructura (usamos temporales $t, no hay que guardarlos)
    lw $t0, 0($a0)          # $t0 = signo
    lw $t1, 4($a0)          # $t1 = módulo total

    # 2. Manejo del Signo (Optimizado)
    li $t2, '+'             # Asumimos positivo por defecto
    beqz $t0, escribir_signo
    li $t2, '-'             # Si no es 0, cambiamos a negativo
    
escribir_signo:
    sb $t2, 0($s0)
    addi $s0, $s0, 1

    
    srl $a0, $t1, 4         # $a0 = Parte entera (módulo >> 4) 
    andi $s1, $t1, 0xF      # $s1 = Parte fraccionaria (módulo & 0xF) optimizado sin cargarlo en un temporal

    # 4. Llamada a itoa
    # $a0 ya tiene la parte entera cargada arriba
    move $a1, $s0           
    jal itoa                
    move $s0, $v0           # Actualizar puntero con el retorno de itoa

    # 5. Manejo de Fracción
    beqz $s1, fxtoa_terminar # Si fracción es 0, terminamos

    # Escribir punto decimal
    li $t2, '.'
    sb $t2, 0($s0)
    addi $s0, $s0, 1

bucle_fraccion:
    li $t4, 10              # Cargar constante 10
    mul $s1, $s1, $t4       # fraccion = fraccion * 10
    
    # Obtener el dígito (desplazamiento >> 4 es dividir por 16)
    srl $t3, $s1, 4         
    
    # Quedarse con el resto para la siguiente iteración
    andi $s1, $s1, 0xF      
    
    addi $t3, $t3, '0'      
    sb $t3, 0($s0)
    addi $s0, $s0, 1
    
    # Si el resto ($s1) es 0, terminamos. 
    bnez $s1, bucle_fraccion

fxtoa_terminar:
    sb $zero, 0($s0)        # Null terminator

    # Restaurar pila y retornar
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    addi $sp, $sp, 12
    jr $ra
    	
addfx:
    	# NO tocamos el $sp. Usamos registros $t directamente.
    
    	# Cargar datos directamente de los punteros $a0 y $a1
    	lw $t3, 0($a0)     # Signo 1
    	lw $t4, 0($a1)     # Signo 2
    	# Cargar módulos (aprovechamos el delay de carga si fuera necesario, aqui directo)
    	lw $t0, 4($a0)     # Modulo 1
    	lw $t1, 4($a1)     # Modulo 2
    
    	# Comparar signos
    	bne $t3, $t4, addfx_diferentes
    
	addfx_iguales:
    	addu $t2, $t0, $t1      # Suma sin excepción automática
    
    	# Chequeo Overflow (si resultado es menor que operando, hubo vuelta)
    	sltu $t5, $t2, $t0      
    	bnez $t5, error_overflow_addfx
    
    	# Guardar resultado directamente en $a2
    	sw $t3, 0($a2)          # Signo (es igual al de los operandos)
    	sw $t2, 4($a2)          # Módulo sumado
    	li $v0, 0               # Todo OK
    	jr $ra                  # Retorno inmediato

	addfx_diferentes:
    	# Determinar cual es mayor
    	bge $t0, $t1, addfx_mod1_mayor
    
	addfx_mod2_mayor:
    	sub $t2, $t1, $t0       # Mod2 - Mod1
    	sw $t4, 0($a2)          # Signo del mayor (Signo 2)
    	sw $t2, 4($a2)          # Resultado resta
    	li $v0, 0
    	jr $ra
    
	addfx_mod1_mayor:
    	sub $t2, $t0, $t1       # Mod1 - Mod2
    	sw $t3, 0($a2)          # Signo del mayor (Signo 1)
    	sw $t2, 4($a2)          # Resultado resta
    	li $v0, 0
    	jr $ra
    
	error_overflow_addfx:
    	li $v0, 1
    	jr $ra
    	
subfx:
    	# NO tocamos el $sp.
    
    	# 1. Cargar operandos
    	lw $t3, 0($a0)     # Signo 1
    	lw $t4, 0($a1)     # Signo 2 (Original)
    	lw $t0, 4($a0)     # Modulo 1
    	lw $t1, 4($a1)     # Modulo 2
    
    	# 2. Invertir el signo del segundo operando SOLO en el registro $t4
    	# Si era 0 pasa a 1, si era 1 pasa a 0. (XOR con 1 hace esto)
    	xori $t4, $t4, 1   
    
    	# 3. A partir de aquí, es IDENTICO a la lógica de addfx
    	# (Comparamos el signo modificado con el signo 1)
    
   	bne $t3, $t4, subfx_diferentes  # Nota: etiquetas propias para no liar al ensamblador
    
	subfx_iguales:
    	addu $t2, $t0, $t1
    	sltu $t5, $t2, $t0
    	bnez $t5, error_overflow_subfx
    
    	sw $t3, 0($a2)
    	sw $t2, 4($a2)
    	li $v0, 0
    	jr $ra

	subfx_diferentes:
    	bge $t0, $t1, subfx_mod1_mayor
    
	subfx_mod2_mayor:
    	sub $t2, $t1, $t0
    	sw $t4, 0($a2)     # OJO: Usamos el signo invertido ($t4)
    	sw $t2, 4($a2)
    	li $v0, 0
    	jr $ra
    
	subfx_mod1_mayor:
    	sub $t2, $t0, $t1
    	sw $t3, 0($a2)
    	sw $t2, 4($a2)
    	li $v0, 0
    	jr $ra

	error_overflow_subfx:
    	li $v0, 1
    	jr $ra
    	
mulfx:
    	lw $t0, 0($a0)    # signo1
    	lw $t1, 4($a0)    # modulo1
    	lw $t2, 0($a1)    # signo2
    	lw $t3, 4($a1)    # modulo2

    	# Calculo Signo (XOR)
    	xor $t4, $t0, $t2
    	sw  $t4, 0($a2)   # Guardar signo resultado

    	# Multiplicación
    	mult $t1, $t3
    	mfhi $t5          # Parte alta
    	mflo $t6          # Parte baja

   	 # Verificar Overflow y ajustar (tu lógica estaba bien, solo cambiamos registros)
    	sll $t7, $t5, 28
    	srl $t6, $t6, 4
   	or  $t6, $t6, $t7 # Resultado final módulo
    
    	srl $t5, $t5, 4   # Verificar si queda algo en HI
    	bnez $t5, mulfx_error

    	# Todo ok
    	sw  $t6, 4($a2)
    	li  $v0, 0
    	jr  $ra

	mulfx_error:
    	li  $v0, 1
    	jr  $ra
operafx:
    addi $sp, $sp, -36
    sw $ra, 0($sp)
    sw $s0, 4($sp)    # cadena de operaciones
    sw $s1, 8($sp)    # cadena de resultado
    sw $s2, 12($sp)   # resultado acumulado (estructura fixp)
    sw $s3, 16($sp)   # operando actual (estructura fixp)
    sw $s4, 20($sp)   # operador actual
    sw $s5, 24($sp)   # temp1 (estructura fixp)
    sw $s6, 28($sp)   # temp2 (estructura fixp)
    sw $s7, 32($sp)   # temp3 (estructura fixp)

    move $s0, $a0     # cadena operaciones
    move $s1, $a1     # cadena resultado

    # Reservar espacio para 3 estructuras fixp (cada una 8 bytes: 4 para signo, 4 para módulo)
    addi $sp, $sp, -24
    move $s5, $sp        # temp1
    addi $s6, $s5, 8     # temp2  
    addi $s7, $s6, 8     # temp3

    # Inicializar: leer primer operando
    move $a0, $s0
    move $a1, $s7
    jal atofx
    bnez $v0, operafx_fin  # Si hay error, saltar
    move $s0, $v1        # Actualizar puntero (asumiendo que atofx devuelve en $v1 el puntero actualizado)
    move $s2, $s7        # resultado acumulado = primer operando

	operafx_bucle:
    		# Saltar espacios
    		li $t0, ' '
	operafx_saltar_espacios:
    		lb $t1, 0($s0)
    		bne $t1, $t0, operafx_buscar_operador
    		addi $s0, $s0, 1
    		j operafx_saltar_espacios
	
	operafx_buscar_operador:
    # Verificar si llegamos al final
   		lb $t1, 0($s0)
    		beqz $t1, operafx_final  # Si es fin de cadena, terminar

    		# Verificar operadores
    		li $t2, '+'
    		li $t3, '-'
    		li $t4, '*'
    		li $t5, '/'
    		beq $t1, $t2, operafx_operador
    		beq $t1, $t3, operafx_operador
    		beq $t1, $t4, operafx_operador
    		beq $t1, $t5, operafx_operador

    		# Si no es operador, error de formato
    		j operafx_error_formato

	operafx_operador:
    		# Guardar operador
    		move $s4, $t1
    		addi $s0, $s0, 1  # Avanzar al siguiente carácter
    		li $t0, ' '
    		
	operafx_saltar_espacios_despues:
    		lb $t1, 0($s0)
    		bne $t1, $t0, operafx_leer_operando
    		addi $s0, $s0, 1
    		j operafx_saltar_espacios_despues

	operafx_leer_operando:
    		# Verificar que no sea fin de cadena
    		lb $t1, 0($s0)
    		beqz $t1, operafx_error_formato  # Si termina después de operador, error

    		# Leer siguiente operando
    		move $a0, $s0
    		move $a1, $s5
    		jal atofx
    		bnez $v0, operafx_fin  # Si hay error, saltar
    		move $s0, $v1        # Actualizar puntero

    		# Realizar operación: $s2 (acumulado) $s4 (operador) $s5 (operando) -> guardar en $s6
    		li $t0, '+'
    		li $t1, '-'
    		li $t2, '*'
    		li $t3, '/'
    		beq $s4, $t0, operafx_suma
    		beq $s4, $t1 operafx_resta
    		beq $s4, $t2, operafx_multiplica
    		beq $s4, $t3, operafx_divide
    		j operafx_error_formato

	operafx_suma:
    		move $a0, $s2
    		move $a1, $s5
    		move $a2, $s6
    		jal addfx
    		j operafx_verificar_error

	operafx_resta:
    		move $a0, $s2
    		move $a1, $s5
    		move $a2, $s6
    		jal subfx
    		j operafx_verificar_error

	operafx_multiplica:
    		move $a0, $s2
    		move $a1, $s5
    		move $a2, $s6
    		jal mulfx
    		j operafx_verificar_error

	operafx_divide:
    		move $a0, $s2
    		move $a1, $s5
    		move $a2, $s6
    		jal divfx
    		j operafx_verificar_error

	operafx_verificar_error:
    		beqz $v0, operafx_copiar # Si es 0, éxito
    
    		li $t9, 1
    		beq $v0, $t9, operafx_convertir_overflow
    		j operafx_fin
    
	operafx_convertir_overflow:
		li $v0, 2
		j operafx_fin
	
	operafx_copiar:
    		# Copiar resultado de $s6 a $s2 (acumulado)
    		lw $t0, 0($s6)
    		lw $t1, 4($s6)
    		sw $t0, 0($s2)
    		sw $t1, 4($s2)
    
    		j operafx_bucle

	operafx_final:
    		# Convertir el resultado acumulado a cadena
    		move $a0, $s2
    		move $a1, $s1
    		jal fxtoa
    		li $v0, 0
    		j operafx_fin

	operafx_error_formato:
    		li $v0, 1
    
	operafx_fin:
    		addi $sp, $sp, 24   # Liberar las 3 estructuras fixp
    		lw $ra, 0($sp)
    		lw $s0, 4($sp)
    		lw $s1, 8($sp)
    		lw $s2, 12($sp)
    		lw $s3, 16($sp)
    		lw $s4, 20($sp)
    		lw $s5, 24($sp)
    		lw $s6, 28($sp)
    		lw $s7, 32($sp)
    		addi $sp, $sp, 36
    		jr $ra

atoi:
	li $v0, 0          # contador = 0
    	li $v1, 0          # error = 0, si no se comete ninguno
    	li $t0, 1          # signo = +1
	li $t5, 0	  # se ha leido algun numero

	quitar_espacios:
    	lb $t1, 0($a0)			#cargamos el primer byte en t1
    	bne $t1, ' ', mirar_signo	#si no es un espacio miramos si es un signo
    	addi $a0, $a0, 1			#si es un espacio sumamos uno al contador
    	j quitar_espacios		#y volvemos a ver si hay mas espacios


	mirar_signo:
    	lb   $t1, 0($a0)			#cargamos el primer byte en t1
    	beq  $t1, '+', mas		#si es "+" saltamos a mas
    	beq  $t1, '-', menos		#si es "-" saltamos a menos
    	j    numeros			#si no es ninguno de esos vamos a numeros

	mas:
    	addi $a0, $a0, 1			
    	j    numeros			#añadimos uno al contador y saltamos a numeros

	menos:
    	li   $t0, -1			#"-" cambiamos el piloto o contador del signo
    	addi $a0, $a0, 1			#añadimos uno al contador
    	j    numeros			#saltamos a numeros

	numeros:
    	lb   $t1, 0($a0)			#cargamos el primer byte en t1
    	beq  $t1, $zero, fin1     	#si la cadena ha acabado saltamos a fin1

    	blt  $t1, '0', fin1           	#si no esta entre 0 y 9 saltamos a fin1
    	bgt  $t1, '9', fin1

    	addi $t1, $t1, -48               #convertimos t1 a el digito correspondiente restando 48 por la tabla ascii
    	addi $t5, $t5, 1			#sumamos uno al contador de ya se ha leido un digito

	li   $t2, 214748364       	# cargamos en t2 el limite de 2^31 pero sin la ultima cifra para tratar las excepciones
	bgt  $v0, $t2, error2     	#si es mayor hay overflow seguro 

	beq  $v0, $t2, comprobar		#si es igual el contenido de v0, el numero, saltamos a comprobar
	j    seguir_atoi            	#sino, saltamos a seguir

	comprobar:
   	li   $t4, 1			
   	beq  $t0, $t4, positivo_atoi	#comprobamos el signo pq el limite es diferente si es un numero positivo o negativo
   	j negativo_atoi

	positivo_atoi:
    	li   $t3, 7             #cargamos el ultimo dígito permitido para positivo
    	ble  $t1, $t3, seguir	#si es menor, no hay overflow y se sigue
    	j error2			#si es mayor hay overflow y saltamos a error2

	negativo_atoi:
    	li   $t3, 8             #cargamos el último dígito permitido para negativo
    	ble  $t1, $t3, seguir	#si es menor no hay overflow y seguimos
    	j error2			#sino hay overflow y saltamos a error2
    				
	seguir_atoi:	
	li $t6, 10				#aqui solo llega si no hay overflow
    	mul  $v0, $v0, $t6		#multiplicamos por 10 el num almacenado para solo poder sumarle la cifra y que quede igual
    	add  $v0, $v0, $t1		#sumamos el digito

    	addi $a0, $a0, 1			#añadimos 1 al contador
    	j    numeros			#saltamos a numeros a por el siguiente
	fin1:
	beq $t5, $zero, error1 		#para por si no llegamos a convertir un numero, que de el error 1 de que no hay
	fin_atoi:
    	mul  $v0, $v0, $t0              #aplicamos signo multiplicando por t0
    	move $v1, $a0 
    	jr   $ra			

	error1:
    	li   $v1, 1
    	jr   $ra

	error2:		
    	li   $v1, 2
    	jr   $ra


itoa:
        move   $t0, $a0       
        move   $t1, $a1       
        li     $t2, 0         
        li     $t4, 0         
        li     $t6, 10         

        bltz   $t0, negativo_itoa
        j      inic

	negativo_itoa:
        li     $t2, 1
        sub   $t0, $zero, $t0  

	inic:
        beq    $t0, $zero, siguiente

	dividir:
        div   $t0, $t6          
        mfhi   $t3             
        mflo   $t0                
        addi   $t3, $t3, 48      
        sb     $t3, 0($t1)      
        addi   $t1, $t1, 1
        addi   $t4, $t4, 1
        bne    $t0, $zero, dividir

	siguiente:
        beq    $t4, $zero, escribir0
        j      apuntar

	escribir0:
        li     $t3, '0'
        sb     $t3, 0($t1)
        addi   $t1, $t1, 1
        addi   $t4, $t4, 1

	apuntar:
        beq    $t2, $zero, seguir
        li     $t3, '-'
        sb     $t3, 0($t1)   
        addi   $t1, $t1, 1
        addi   $t4, $t4, 1

	seguir:
        sb     $zero, 0($t1)
        move   $t8, $a1
        add    $t9, $a1, $t4
        addi   $t9, $t9, -1

	invertir:
        bge    $t8, $t9, fin_itoa
        lbu    $t3, 0($t8) 
        lbu    $t5, 0($t9)
        sb     $t5, 0($t8)
        sb     $t3, 0($t9)
        addi   $t8, $t8, 1
        addi   $t9, $t9, -1
        j      invertir
	
	fin_itoa:
	move   $v0, $t1 
        jr     $ra

