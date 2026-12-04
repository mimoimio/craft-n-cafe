```
# Lab 2
	.data
arrayOne: .word 0xaa,0xbb,0xcc,0xdd

	.text
	li	$s2,0x1122		# 1
	li	$s3,250			# 1
	la	$s5,arrayOne	# 2
	li	$t2,0			# 1
# total = 5

loop:	lb	$t1,arrayOne($t2)	# 3
	addi	$t2,$t2,4	# 1 
	andi	$t1,$t1,0x00ff	# 1
	xori	$s4,$t1,0xffff	# 1
	sb	$s4,0x10($s5)	# 1
	bne	$t1,0xcc,loop	# 2
# total = 9 
# loop exits when $t1 == 0xcc

```