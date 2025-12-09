@ ARM Assembly - lab 2
@ Group Number : 20

	.text 	@ instruction memory
	.global main
main:
	@ stack handling, will discuss later
	@ push (store) lr to the stack
	sub sp, sp, #4
	str lr, [sp, #0]

	@ load values
	mov r0, #10
	mov r1, #5
	mov r2, #7
	mov r3, #-8

	
	@ Write YOUR CODE HERE
	
	@	Sum = 0;
	@	for (i=0;i<10;i++){
	@			for(j=5;j<15;j++){
	@				if(i+j<10) sum+=i*2
	@				else sum+=(i&j);	
	@			}	
	@	} 
	@ Put final sum to r5


	@ ---------------------
	@ sum in r5, i in r6, j in r7
	
	
	mov r5, #0		@ sum = 0;
	
	mov r6, #0			@ i = 0;
loop1:
	cmp r6, #10			@ compares i with 10
	bge exit1			@ if (i >= 10) goto exit1;
	
	mov r7, #5				@ j = 5;
loop2:
	cmp r7, #15				@ compares j with 15
	bge exit2				@ if (j >= 15) goto exit2;
	
	add r8, r6, r7				@ r8(temp) = i + j;
	cmp r8, #10					@ compares (i + j) with 10
	
	addlt r5, r5, r6, lsl #1	@ if ( i + j < 10) sum += (i << 1);
	
	and r8, r6, r7				@ r8(temp) = i & j;
	addge r5, r5, r8			@ else sum += (i & j);
	
	add r7, r7, #1			@ j++;
	b loop2					@return to top of loop2
	
exit2:
	
	add r6, r6, #1		@ i++;
	b loop1				@ return to top of loop1
	
	
exit1:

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
format: .asciz "The Answer is %d (Expect 300 if correct)\n"

