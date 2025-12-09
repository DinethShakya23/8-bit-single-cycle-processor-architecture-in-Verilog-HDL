@ ARM Assembly - exercise 6 
@ Group Number : 18

	.text 	@ instruction memory
	
	
@ Write YOUR CODE HERE	

@ ---------------------	



fact:
	mov r2,#1     //r5 (factorial) = 1
	b b1          //go to 'b1' branch
b1:
	cmp r0,#1    //compare n(r0) and 1
	bgt b2      //go to 'b2' branch if n>1 (skipped if n<=1)
	mov r0,r2    //move r2 to r0 (output register)
	mov pc,lr    //return to the caller function (Where the callee function was called)

b2:
	mul r3,r2,r0    //factorial = factorial * n
	sub r0,r0,#1    //n = n - 1
	mov r2,r3       //factorial = r3
	b b1            //go to 'b1' branch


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

