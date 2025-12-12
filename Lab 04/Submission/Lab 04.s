@ Lab -04
@ Group number - 18	
	
	
	.text

	.global main
main:
	@ store lr in the stack
	sub sp, sp, #4
	str lr, [sp, #0]
	
	@ stack for input
	sub sp, sp, #4
	
	@ print for integer number
	ldr r0, =format1
	bl printf
	
	@ input for integer number
	ldr r0, =formats
	mov r1, sp
	bl scanf
	
	@ copy what we input in to the r4 register
	ldr r4, [sp, #0]
	
	@ releasing stack
	add sp, sp, #4
	
	cmp r4, #0         @counter for number of strings that user unput
	beq exit
	blt Invalid
	mov r5, #0

begining:
	cmp r4, r5
	beq exit
	
	@format for printf
	ldr r0, =formati
	mov r1, r5
	bl printf
	
	sub sp, sp, #201
	
	@scanf for string
	ldr r0, =formats1
	mov r1, sp
	bl scanf
	
	@ entered string x stored in r6
	mov r6, sp
	
	ldr r0, =formato
	mov r1, r5
	bl printf
	
	@ count for number of characters
	mov r8, #0          
L1:
	add r7, r8, r6       @ address of x[i] in r7
	ldrb r3, [r7, #0]	 @ r3 gets x[i]
	cmp r3, #0			 @ checking for null character
	beq L2               @ if null character reach stop the count and branch to L2 
	add r8, r8, #1       @ count increment by 1
	b L1
	
L2:
	sub sp,sp,r8         @ Creating space for the reverse string
	sub sp,sp,#1		 @ Creating space for null character
	mov r11,sp           @ r11 gets address of the reverse string
	sub r7,r7,#1		 @ now r7 is in null character, Therefore r7 gets last character of x string by reducing 1
	mov r9,#0			 @ counter for reverse string
	
L3:
	cmp r9,r8            
	beq print             
	ldrb r12,[r7,#0]     @ r12 gets Address of reverse string 
	add r3,r11,r9        @ address of y[counter for reverse string] in r3
	strb r12,[r3,#0]     @ store r12 value in r3 register
	add r9,r9,#1		 @ counter incrementby 1
	sub r7,r7,#1         @ r7 gets one char left in string x
	
	b L3
	
print:
	add r5, r5, #1       @ increment counter for number of strings that user input by 1
	mov r9,#0            @ reset counter for reverse string 
	
	@ printing the reverse string
	ldr r0, =formato1
	mov r1, r11
	bl printf
	
	@ releasing stack
	add sp, sp, #201
	add sp,sp,r8
	add sp,sp,#1
	
	b begining
	
	
	
Invalid:
	@ printing invalid number input (number<0)
	ldr r0, =formatn
	bl printf
	b exit
	
	
exit:
	@reliasing stack
	ldr	lr, [sp, #0]
	add	sp, sp, #4
	mov	pc, lr

	.data
format1: .asciz "Enter the number of strings :"
formats: .asciz "%d"
formatn: .asciz "Invalid Number\n"
formati: .asciz "Enter input string %d: "
formats1: .asciz "%*c%[^\n]"
formato: .asciz "Output string %d is…\n"
formato1: .asciz "%s\n"
