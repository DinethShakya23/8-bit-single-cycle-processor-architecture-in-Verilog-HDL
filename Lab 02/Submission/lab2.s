@ ARM Assembly - lab 2
@ Group Number : 18

	.text 	@ instruction memory
	.global main
main:
	@ stack handling, will discuss later
	@ push (store) lr to the stack
	sub sp, sp, #4
	str lr, [sp, #0]

	@ load values
	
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
	mov r5,#0      // r5 gets value 0(sum gets value 0)
	mov r1,#0      // r1 gets value 0(i gets value 0)
	
loop1:
	cmp r1,#10   // compare value in r1 register and value 10
	bge exit     // if r1 value is greater than or equal to value 10 then branch to exit label	
	mov r2,#5     // r2 gets value 5(j gets value 5)
loop2:	
	cmp r2,#15   // compare value in r2 register and value 15
	bge loop2ex     // if r2 value is greater than or equal to value 15 then branch to loop2ex label
	add r3,r1,r2  // r3 gets i+j
	cmp r3,#10    // compare value in r3 register and value 10
	blt L1
	and r4,r1,r2  // if above condition is not satisfied r4 gets i&j
	add r5,r5,r4  // if above condition is not satisfied r5 gets r5+r4
	add r2,r2,#1  // if above condition is not satisfied j gets j+1
	b loop2       // if not branch to loop2ex, until it branch to loop2ex we branch to loop2
	
loop2ex:
	add r1,r1,#1  // i gets i+1
	b loop1       // after i increment by 1 brnach to loop1 
	
L1:
	add r5,r5,r1,lsl #1 // r5 gets r5+(r1*2)
	add r2,r2,#1        // j gets j+1
	b loop2             // if not branch to loop2ex, until it branch to loop2ex we branch to loop2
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
format: .asciz "The Answer is %d (Expect 300 if correct)\n"

