.data
	Entrada_str:	.asciiz "Algoritmo de división con restauración\n\n"
	Cociente_str:	.asciiz "Cociente: "
	Resto_str:	.asciiz "\nResto: "
	Dividendo_str:	.asciiz "Dividendo: "
	Divisor_str:	.asciiz "Divisor: "
	errorDividendo: .asciiz "Error: Dividendo fuera de rango"
	errorDivisor: .asciiz "Error: Divisor fuera de rango"
	errorCero: .asciiz "Error: División entre cero"
	Cabecera_str: .asciiz "\nIteración\tP_HI\t\t P_LO\n"
	Pinicial_str:  .asciiz "P:\t "
	
	.macro print_tab
	li $a0, '\t'		# Imprimimos línea en blanco
	li $v0, 11
	syscall
	.end_macro

	.macro print_salto
	li $a0, '\n'		# Imprimimos línea en blanco
	li $v0, 11
	syscall
	.end_macro
		
.text
	main:
		la $a0, Dividendo_str	#Ask for the dividendo
		li $v0, 4
		syscall
		
		li $v0, 5
		syscall
		move $s0, $v0 		#Store the dividendo in s0
		
		li $t0, 0		#Check if the number is in range
		li $t1, 65535		#Max 16-bit unsigned value 
		blt $s0, $t0, error_dividendo
		bgt $s0, $t1, error_dividendo
		
		la $a0, Divisor_str		#Ask for the divisor
		li $v0, 4
		syscall
		
		li $v0, 5
		syscall
		move $s1, $v0		#Store the divisor in s1
		
		blt $s1, $t0, error_divisor	#Check if the number is in range
		bgt $s1, $t1, error_divisor
		li $t0, 0
		beq $t0, $s1, error_cero	#Ensure divisor is not zero
		
		
		la $a0, Entrada_str	#Print the algoritm message
        	li $v0, 4
        	syscall
		
		move $a0, $s0		#Pass the correct parameters to the function
		move $a1, $s1
		jal divisionR
		move $s2, $v0		#Store the return values to print them
		move $s3, $v1
		
		la   $a0, Resto_str	#print the result of the resto
    		li   $v0, 4
    		syscall
    		move $a0, $s3
    		li   $v0, 1
    		syscall
    		
    		print_salto
    		
		la $a0, Cociente_str	#print the result of the cociente
		li $v0, 4
    		syscall
    		move $a0, $s2
    		li $v0, 1
    		syscall
    		
    		print_salto
    		
    		j fin
		
		#error messages
		error_cero:
			la $a0, errorCero
			li $v0, 4
			syscall
			j fin
		
		error_divisor:
			la $a0, errorDivisor
			li $v0, 4
			syscall
			j fin
		
		error_dividendo:
			la $a0, errorDividendo
			li $v0, 4
			syscall
		
		fin:
			li $v0, 10	#exit
			syscall
			
#-----------------------------------------------FUNCIONES-----------------------------------------
divisionR:
	addi $sp, $sp, -24	#store the values and the registers we will use in the stack
	sw $s0, 0($sp)
	sw $s1, 4($sp)
	sw $s2, 8($sp)
	sw $s3, 12($sp)
	sw $s7, 16($sp)
	sw $ra, 20($sp)
	
	move $s0, $a0		#move the entry parameters to sX registers we will use, s0 is the dividendo s1 is the divisor
	move $s1, $a1
	move $s7, $s0
	
	la $a0, Pinicial_str	#print the "p:" string
    	li $v0, 4
    	syscall
	move $a0, $s7		#initialize P, upper half is 0, lower half is dividendo
	jal printB
	print_salto
	
	la $a0, Divisor_str		#print the divisor string
    	li $v0, 4
    	syscall
	sll $a0, $s1, 16		#Shift divisor to the upper half to align with P_HI for subtraction
	jal printB
	print_salto
	
	la $a0, Cabecera_str		#print the header
    	li $v0, 4
    	syscall
    
	li $s2, 0		#store 16 as the counter
	
	bucle_divisionR:
		sll $s7, $s7, 1		#s7 << 1 (Shift P left by 1 bit to process the next bit of the dividend)
		
		srl $s3, $s7, 16 	#s3 = P_HI
		sub $s3, $s3, $s1	#P_HI = P_HI - Divisor
		
		bltz $s3, restore	#if P < 0, then P_hi = P_hi + Divisor
		
		ori $s7, $s7, 1		#if P >= 0 , p0 is 1
		j update_p
		
		restore:
			add $s3, $s3, $s1	#restore adding the divisor to P_HI
		
		update_p:
			sll $s7, $s7, 16	#clean s7
			srl $s7, $s7, 16
			
			sll $t0, $s3, 16	#move P_HI 
			or $s7, $s7, $t0	#Combine the updated P_HI with the current P_LO into the main P register
			
			addi $s2, $s2, 1	#i++
			move $a0, $s2
			li $v0, 1
			syscall			#print the iteration number
			print_tab
			move $a0, $s7
			jal printB		#print B 
			print_salto
			
			li $t0, 16			#make sure is 16 iterations
			blt $s2, $t0, bucle_divisionR
			
			andi $v0, $s7, 0xFFFF	#$v0 = Cociente
			srl $v1, $s7, 16	#$v1 = Resto
			
			lw $s0, 0($sp)
			lw $s1, 4($sp)
			lw $s2, 8($sp)
			lw $s3, 12($sp)
			lw $s7, 16($sp)
			lw $ra, 20($sp)
			addi $sp, $sp, 24	#get the values we stored in the stack back and return its space to it
	
			jr $ra

printB:
	addi $sp, $sp, -12
    	sw $ra, 0($sp)
    	sw $s0, 4($sp)
    	sw $s1, 8($sp)

	move $s0, $a0               #s0 = value to print
    	li $s1, 31 		    #position of the actual bit
    	lui $t0, 0x8000             #mask: t0 is 1000 ... 0000 
    	
    	bucle_printB:
    		and $t1, $s0, $t0	#check the actual bit with a mask
    		
    		beq $t1, $zero, imprimir_cero	#if the result is 0, the bit is 0, if not its 1
    		li $a0, 1
    		j imprimir_bit
    	
    	imprimir_cero:
    		li $a0, 0

	imprimir_bit:
    		li $v0, 1               #syscall to print an int
    		syscall
    		
    		bne $s1, 16, no_space		#check if the separator between the upper and lower part is there
    		li $a0, ' '             
    		li $v0, 11              
    		syscall
    		
    	no_space:
    		srl $t0, $t0, 1         #move 1 bit the mask to the right
    		addi $s1, $s1, -1       #sub 1 to the counter
    		bgez $s1, bucle_printB	#continue while counter >= 0

		lw $ra, 0($sp)
    		lw $s0, 4($sp)
    		lw $s1, 8($sp)
    		addi $sp, $sp, 12
    	
    		jr   $ra
