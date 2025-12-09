@ ARM Assembly - exercise 7 
@ Group Number : 18

	.text 	@ instruction memory

	
@ Write YOUR CODE HERE	

@ ---------------------	
Fibonacci:
	sub sp,sp,#12  //create space for 3 registers(12 bytes)
	str r4,[sp,#0] //r4 value store in stack memory last 4 bytes
	str lr,[sp,#4] //save return address on stack
	str r5,[sp,#8] //r5 value store in stack memory
	mov r4,r0      //move r0 value(value n) in to the r4 register
	mov r2,#1      //move value 1 in register r2
	cmp r4,r2      //compare n and value 1
	ble base       //if n<=1 branch to base lable
	sub r0,r4,#1   //get the value of n-1 and store in r0
	bl Fibonacci   //again call the function for n-1 value
	mov r5,r0      //move n-1 in to r5
	sub r0,r4,#2   //get the value of n-2 and store in r0
	bl Fibonacci   //again call the function for n-2 value
	add r0,r0,r5   //get the value of fib(n-1)+fib(n-2)
	ldr r4,[sp,#0] //restore values
	ldr lr,[sp,#4] 
	ldr r5,[sp,#8]
	add sp,sp,#12  //relasing the space that we allocate
	mov pc,lr      //return
	
base:
	mov r0,r4      //r0 gets value of r4
	ldr r4,[sp,#0] //restore values
	ldr lr,[sp,#4]
	ldr r5,[sp,#8]
	add sp,sp,#12  //relasing the space that we allocate
	mov pc,lr      //return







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

