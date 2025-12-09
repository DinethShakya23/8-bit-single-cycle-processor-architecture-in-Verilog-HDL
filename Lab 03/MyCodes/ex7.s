@ ARM Assembly - exercise 7 
@ Group Number : 18

	.text 	@ instruction memory

	
@ Write YOUR CODE HERE	

@ ---------------------	
Fibonacci:
	SUB sp,sp,#12       //decrease the stack pointer
	STR lr,[sp,#8]	    //store return address
	STR r1,[sp,#4]      //stotr r1 in stack
	STR r0,[sp,#0]      //store r0(n) in stack

	CMP r0,#2          //compare n & 2
	BHI L1             //if n>2 go to 'Li' branch (if n<2 skipped)

	MOV r0,#1          //set r0 to 1
	ADD sp,sp,#12      //release space from memory
	MOV pc,lr          //return to caller

L1:
	SUB r0,r0,#1      //n=n-1
	BL Fibonacci      //go to 'Fibonacci' branch (Resursive  call f(n-1))
	MOV r1,r0         //Move r0 value to r1
	LDR r0,[sp,#0]    //load n to r0

	SUB r0,r0,#2      //n=n-2
	BL Fibonacci      //go to 'Fibonacci' branch (Resursive  call f(n-2))
	ADD r0,r0,r1      //r0 = f(n-1) + f(n-2) 
	
	LDR r1,[sp,#4]    //load r1
	LDR lr,[sp,#8]    //load return address
	ADD sp,sp,#12     //release space	  	
	MOV pc,lr         //return 



@ ---------------------
	
	.global main
main:
	@ stack handling, will discuss later
	@ push (store) lr to the stack
	sub sp, sp, #4
	str lr, [sp, #0]

	mov r4, #8 	@the value n

	@ calling the Fibonacci function
	mov r0, r4 	@the arg1 load
	bl Fibonacci
	mov r5,r0
	

	@ load aguments and print
	ldr r0, =format
	mov r1, r4
	mov r2, r5
	bl printf

	@ stack handling (pop lr from the stack) and return
	ldr lr, [sp, #0]
	add sp, sp, #4
	mov pc, lr

	.data	@ data memory
format: .asciz "F_%d is %d\n"

