@ ARM Assembly - lab 3.2 
@ Group Number :

	.text 	@ instruction memory

	
@ Write YOUR CODE HERE	

@ ---------------------	
gcd:
	SUB sp,sp,#12     //acquire space for 3 elements in the stack
	STR r0,[sp,#4]    //store a in the stack
	STR r1,[sp,#8]    //store b in ther stack
	STR lr,[sp,#0]    //store return address in ther stack
	
	CMP r1,#0         //compare b & 0
	BGT L1            //if b>0 go to branch 'L1' (if b<=0 skipped)
	ADD sp,sp,#12     //release alocated space in stack
	MOV pc,lr         //return to caller function

L1:
	BL mod           //go to 'mod' branch
	MOV r1,r0        //move ro value to r1 (r0 = r0%r1)
	LDR r0,[sp,#8]   //ro = b (initial b)
	BL gcd           //go to branch 'gcd'
	LDR lr,[sp,#0]   //load  return address of the 'main' function
	ADD sp,sp,#12    //release alocated stack memory
	mov pc,lr        //return to 'main' function
	
mod:
	CMP r0,r1        //compare a(r0) & b(r1)
	BLT L2           //if a<b go to branch 'L2' (skipped if a>=b)
	SUB r0,r0,r1     //ro = ro - r1
	B mod            //repeat this loop until a<b
	

L2:
	MOV pc,lr       //return to caller function







@ ---------------------	

	.global main
main:
	@ stack handling, will discuss later
	@ push (store) lr to the stack
	sub sp, sp, #4
	str lr, [sp, #0]

	mov r4, #64 	@the value a
	mov r5, #24 	@the value b
	

	@ calling the mypow function
	mov r0, r4 	@the arg1 load
	mov r1, r5 	@the arg2 load
	bl gcd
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
format: .asciz "gcd(%d,%d) = %d\n"

