; ---------------------------------------------------------------------------
; unused/dead code
; weird routine, makes the screen go haywire pretty much

ChecksumError2:
		move.l	d1,-(sp)
		bsr.w	Init_VDP
		move.l	(sp)+,d1

ChecksumError2_Loop:
		move.l	#vdpComm($0000,CRAM,WRITE),(VDP_control_port).l
		move.w	d7,(VDP_data_port).l
		addq.w	#1,d7
		bra.s	ChecksumError2_Loop
; ---------------------------------------------------------------------------
; unused/dead code

ChecksumError:
		move.l	#vdpComm($0000,CRAM,WRITE),(VDP_control_port).l
		moveq	#bytesToWcnt($80),d7

.loop:
		move.w	#$E,(VDP_data_port).l
		dbf	d7,.loop	; fill entire CRAM with red

ChecksumError_Loop:
		bra.s	ChecksumError_Loop

; =============== S U B R O U T I N E =======================================


DetectPAL:
		lea	(VDP_control_port).l,a5
		move.w	#$8174,(a5)		; VDP Command $8174 - Display on, VInt on, DMA on, PAL off
		moveq	#0,d0

.waitForVBlankStart:
		move.w	(a5),d1
		andi.w	#8,d1
		beq.s	.waitForVBlankStart

.waitForVBlankEnd:
		move.w	(a5),d1
		andi.w	#8,d1
		bne.s	.waitForVBlankEnd	; Wait for VBlank to run once

.waitForNextVBlank:
		addq.w	#1,d0
		move.w	(a5),d1
		andi.w	#8,d1
		beq.s	.waitForNextVBlank
		move.w	d0,(V_blank_cycles).w	; Count cycles between VBlanks (likely to detect PAL systems and/or for other timing mechanisms
		rts
; End of function DetectPAL