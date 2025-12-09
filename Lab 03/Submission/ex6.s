@ ARM Assembly - exercise 6 
@ Group Number : 18

	.text 	@ instruction memory
	
	
@ Write YOUR CODE HERE	

@ ---------------------	
fact:	
		mov r2,#1  //i
		mov r3,#1 //fac
	loop: 
		cmp r2,r4   //compare i and the value n
		ble loopcal //if i<= n branch to loopcal
		mov pc,lr   //if above condition is not true return
		
	loopcal:
		mul r0,r2,r3 //r0 register(r0=i*fac)
		mov r3,r0    //mov r0 value to fac register
		add r2,r2,#1 //i=i+1
		b loop       //branch to loop for next iteration








@ ---------------------	

.global main
main:
	@ stack handling, will discuss later
	@ push (store) lr to the stack
	sub sp, sp, #4
	str lr, [sp, #0]

	mov r4, #8 	@the value n

	@ calling the fact function
	mov r0, r4 	@the arg1 load
	bl fact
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
format: .asciz "Factorial of %d is %d\n"

