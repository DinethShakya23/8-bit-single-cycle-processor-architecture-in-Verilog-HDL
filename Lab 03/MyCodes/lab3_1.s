@ ARM Assembly - lab 3.1
@ 
@ Roshan Ragel - roshanr@pdn.ac.lk
@ Hasindu Gamaarachchi - hasindu@ce.pdn.ac.lk

	.text 	@ instruction memory

	
@ Write YOUR CODE HERE	

@ ---------------------	
mypow:

	MOV r2,#1            //r2 = 1

	L1:
		CMP r1,#1    //compare n & 1
		BHS L2       //if n>=1 go to branch 'L2'

		MOV r0,r2    //move(copy) r2(X^n value) to r0
		MOV pc,lr    //retuen address

	L2:
		SUB r1,r1,#1    //n=n-1
		MOV r3,r2      //move(copy) r2(already multiplied values) to r3
		MUL r2,r3,r0   //r2 = r3 * x
		B L1           //go to branch 'L1'

		

@ ---------------------	

	.global main
main:
	@ stack handling, will discuss later
	@ push (store) lr to the stack
	sub sp, sp, #4
	str lr, [sp, #0]

	mov r4, #8 	@the value x
	mov r5, #3 	@the value n
	

	@ calling the mypow function
	mov r0, r4 	@the arg1 load(x)
	mov r1, r5 	@the arg2 load(n)
	bl mypow
	mov r6,r0
	

	@ load aguments and print
	ldr r0, =format
	mov r1, r4
	mov r2, r5
	mov r3, r6
	bl printf

	@ stack handling (pop lr from the stack) and return
	ldr lr, [sp, #0]
	add sp, sp, #4
	mov pc, lr

	.data	@ data memory
format: .asciz "%d^%d is %d\n"

