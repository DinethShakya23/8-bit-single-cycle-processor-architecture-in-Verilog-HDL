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
   	
	mov r5,#0    // r5 gets 0(j=0)
	mov r0,#0    // r0 hets 0(i=0)
		
	loop :	CMP r0,#10   // copmare i and 10
		BGE Exit     // go to 'Exit' branch (skipped if i<10)
 
		ADD r5,r5,r0  // r5 gets j+i
		ADD r0,r0,#1  // r0 gets i+1
		
		B loop        // go to 'loop' branch

	Exit :                // 'Exit' bramch
	
	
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

