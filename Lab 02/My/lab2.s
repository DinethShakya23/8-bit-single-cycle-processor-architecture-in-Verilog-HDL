@ ARM Assembly - lab 2
@ Group Number :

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

	mov r0,#0    //sum = 0
	mov r1,#-1    //r1(i) gets -1

	loop1:	              //'loop1' branch
		ADD r1,r1,#1  //r1(i) gets i+1
		CMP r1,#10    //compare i and 10
		BGE Exit      //go to 'Exit' branch (skipped if i<10)
		mov r2,#5    //r2(j) gets 5

	loop2:	              //'loop2' branch
		CMP r2,#15    //compare j and 15
		BGE loop1     //go to loop 1 (skipped if j<15)
		
		ADD r3,r1,r2  //r3 gets i+j
		CMP r3,#10    //copmare (i+j) and 10
		BGE  Else     //go to 'Else' branch (skipped if i+j <10)
		ADD r0,r0,r1,LSL #1    //r0(sum) gets sum+i*2
		ADD r2,r2,#1           //r2(j) gets j+1
		B loop2               //go to loop 2
		
		
		Else :	AND r4,r1,r2    //r4 gets i & j
			ADD r0,r0,r4    //r0(sum) gets sum+(i & j)
			ADD r2,r2,#1    //r2(j) gets j+1
			B loop2        //go to loop 1

		
	//'Exit' branch
	Exit :    MOV r5,r0    //move the value in r0 to r5
	
	
	
	
	
	
	
	
	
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

