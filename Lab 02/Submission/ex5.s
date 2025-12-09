@ ARM Assembly - exercise 5
@ Group Number :

	.text 	@ instruction memory
	.global main
main:
	@ stack handling, will discuss later
	@ push (store) lr to the stack
	sub sp, sp, #4
	str lr, [sp, #0]
	
	@ Write YOUR CODE HERE
	
	@ j=0;
	@ for (i=0;i<10;i++)
	@ 		j+=i;	
	
	@ Put final j to r5

	@ ---------------------
	mov r5,#0    // r5 gets value 0(j gets value 0)
	mov r0,#0    // r0 gets value 0(i gets value 0)
loop: 
	cmp r0,#10   // compare value in r0 register and value 5
	bge exit     // if r0 value is greater than or equal to value 10 then branch to exit label	
	add r5,r5,r0 // if above condition not exicuted then r5 gets r5+r0
	add r0,r0,#1 // r0 gets r0+1
	b loop
	
exit:	
	
	
	@ ---------------------
	
	
	@ load aguments and print
	ldr r0, =format
	mov r1, r5
	bl printf

	@ stack handling (pop lr from the stack) and return
	ldr lr, [sp, #0]
	add sp, sp, #4
	mov pc, lr

	.data	@ data memory
format: .asciz "The Answer is %d (Expect 45 if correct)\n"

