; =============== S U B R O U T I N E =======================================


Animate_Raw:
		movea.l	$30(a0),a1
; End of function Animate_Raw


; =============== S U B R O U T I N E =======================================


Animate_RawNoSST:
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locretK_84426
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#1,d0
		move.b	d0,anim_frame(a0)
		moveq	#0,d1
		move.b	1(a1,d0.w),d1
		bmi.s	locK_84428
		move.b	(a1),anim_frame_timer(a0)
		move.b	d1,mapping_frame(a0)
; locret3_52CEA:
locretK_84426:
		rts
; ---------------------------------------------------------------------------
; loc3_52CEC:
locK_84428:
		neg.b	d1
		jsr	offK_84434-4(pc,d1.w)
		clr.b	anim_frame(a0)
		rts
; ---------------------------------------------------------------------------
; off3_52CF8:
offK_84434:
		bra.w	AnimateRaw_Restart		;FC
		bra.w	AnimateRaw_Jump			;F8
		bra.w	AnimateRaw_CustomCode		;F4
; ---------------------------------------------------------------------------

AnimateRaw_Jump:
		move.b	2(a1,d0.w),d1
		ext.w	d1
		lea	(a1,d1.w),a1
		move.l	a1,$30(a0)

AnimateRaw_Restart:
		move.b	1(a1),mapping_frame(a0)
		move.b	(a1),anim_frame_timer(a0)
		rts
; ---------------------------------------------------------------------------

AnimateRaw_CustomCode:
		clr.b	anim_frame_timer(a0)
		movea.l	$34(a0),a1
		jmp	(a1)
; End of function Animate_RawNoSST


; =============== S U B R O U T I N E =======================================


Animate_RawAdjustFlipX:
		movea.l	$30(a0),a1
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locretK_84496
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#1,d0
		move.b	d0,anim_frame(a0)
		moveq	#0,d1
		move.b	1(a1,d0.w),d1
		bmi.s	locK_84428
		bclr	#6,d1
		beq.s	locK_8448E
		bchg	#0,render_flags(a0)
; loc3_52D52:
locK_8448E:
		move.b	(a1),anim_frame_timer(a0)
		move.b	d1,mapping_frame(a0)
; locret3_52D5A:
locretK_84496:
		rts
; End of function Animate_RawAdjustFlipX

; ---------------------------------------------------------------------------

Animate_RawAdjustFlipY:
		movea.l	$30(a0),a1
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locretK_844CC
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#1,d0
		move.b	d0,anim_frame(a0)
		moveq	#0,d1
		move.b	1(a1,d0.w),d1
		bmi.w	locK_84428
		bclr	#6,d1
		beq.s	locK_844C4
		bchg	#1,render_flags(a0)
; loc3_52D88:
locK_844C4:
		move.b	(a1),anim_frame_timer(a0)
		move.b	d1,mapping_frame(a0)
; locret3_52D90:
locretK_844CC:
		rts

	if ~~Sonic3_Alone
; =============== S U B R O U T I N E =======================================


Animate_ExternalPlayerSprite:
		subq.b	#1,anim_frame_timer(a1)
		bpl.s	locK_84500
		move.b	(a2),anim_frame_timer(a1)
		moveq	#0,d0
		move.b	anim_frame(a1),d0
		addq.b	#2,d0
		move.b	d0,anim_frame(a1)
		move.b	1(a2,d0.w),d1
		beq.s	locK_84504
		move.b	d1,mapping_frame(a1)
		bclr	#0,render_flags(a1)
		tst.b	2(a2,d0.w)
		beq.s	locK_84500
		bset	#0,render_flags(a1)

locK_84500:
		jmp	Player_Load_PLC2(pc)
; ---------------------------------------------------------------------------

locK_84504:
		jsr	Player_Load_PLC2(pc)
		movea.l	$34(a0),a1
		jmp	(a1)
; End of function Animate_ExternalPlayerSprite


; =============== S U B R O U T I N E =======================================


Animate_RawCheckResult:
		movea.l	$30(a0),a1
; End of function Animate_RawCheckResult


; =============== S U B R O U T I N E =======================================


Animate_RawNoSSTCheckResult:
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locK_8453E
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#1,d0
		move.b	d0,anim_frame(a0)
		lea	1(a1,d0.w),a2
		moveq	#0,d1
		move.b	(a2)+,d1
		cmpi.b	#-1,d1
		beq.s	locK_84542
		move.b	(a1),anim_frame_timer(a0)
		move.b	d1,mapping_frame(a0)
		moveq	#1,d2
		rts
; ---------------------------------------------------------------------------

locK_8453E:
		moveq	#0,d2
		rts
; ---------------------------------------------------------------------------

locK_84542:
		move.b	(a2)+,d1
		neg.b	d1
		jsr	offK_84552-4(pc,d1.w)
		clr.b	anim_frame(a0)
		moveq	#-1,d2
		rts
; End of function Animate_RawNoSSTCheckResult

offK_84552:
		bra.w	locK_8456A
; ---------------------------------------------------------------------------
		bra.w	locK_8455E
; ---------------------------------------------------------------------------
		bra.w	locK_84576
; ---------------------------------------------------------------------------

locK_8455E:
		move.b	(a2)+,d1
		ext.w	d1
		lea	(a1,d1.w),a1
		move.l	a1,$30(a0)

locK_8456A:
		move.b	1(a1),mapping_frame(a0)
		move.b	(a1),anim_frame_timer(a0)
		rts
; ---------------------------------------------------------------------------

locK_84576:
		clr.b	anim_frame_timer(a0)
		movea.l	$34(a0),a1
		jmp	(a1)

; =============== S U B R O U T I N E =======================================


Set_Raw_Animation:
		move.l	a1,$30(a0)
		clr.b	anim_frame(a0)
		clr.b	anim_frame_timer(a0)
		rts
; End of function Set_Raw_Animation


; =============== S U B R O U T I N E =======================================


Stop_Object:
		clr.w	x_vel(a1)
		clr.w	y_vel(a1)
		clr.w	ground_vel(a1)
		rts
; End of function Stop_Object
	endif

; =============== S U B R O U T I N E =======================================


Animate_RawMultiDelay:
		movea.l	$30(a0),a1

Animate_RawNoSSTMultiDelay:
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locK_845C8
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#2,d0
		move.b	d0,anim_frame(a0)
		moveq	#0,d1
		move.b	(a1,d0.w),d1
		bmi.s	locK_845CC
		move.b	d1,mapping_frame(a0)
		move.b	1(a1,d0.w),anim_frame_timer(a0)
		moveq	#1,d2
		rts
; ---------------------------------------------------------------------------
; loc3_52DBE:
locK_845C8:
		moveq	#0,d2
		rts
; ---------------------------------------------------------------------------
; loc3_52DC2:
locK_845CC:
		neg.b	d1
		jsr	offK_845D8-4(pc,d1.w)
		clr.b	anim_frame(a0)
		rts
; ---------------------------------------------------------------------------
; off3_52DCE:
offK_845D8:
		bra.w	locK_845F2
		bra.w	locK_845E4
		bra.w	locK_84600
; ---------------------------------------------------------------------------
; loc3_52DDA:
locK_845E4:
		move.b	1(a1,d0.w),d1
		ext.w	d1
		lea	(a1,d1.w),a1
		move.l	a1,$30(a0)
; loc3_52DE8:
locK_845F2:
		move.b	(a1),mapping_frame(a0)
		move.b	1(a1),anim_frame_timer(a0)
		moveq	#1,d2
		rts
; ---------------------------------------------------------------------------
; loc3_52DF6:
locK_84600:
		clr.b	anim_frame_timer(a0)
		movea.l	$34(a0),a1
		jsr	(a1)
		moveq	#-1,d2
		rts
; End of function Animate_RawMultiDelay

; =============== S U B R O U T I N E =======================================


Animate_RawMultiDelayFlipX:
		movea.l	$30(a0),a1

Animate_RawNoSSTMultiDelayFlipX:
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locK_84646
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#2,d0
		move.b	d0,anim_frame(a0)
		moveq	#0,d1
		move.b	(a1,d0.w),d1
		bmi.s	locK_845CC
		bclr	#6,d1
		beq.s	locK_84638
		bchg	#0,render_flags(a0)
; loc3_52E2E:
locK_84638:
		move.b	d1,mapping_frame(a0)
		move.b	1(a1,d0.w),anim_frame_timer(a0)
		moveq	#1,d2
		rts
; ---------------------------------------------------------------------------
; loc3_52E3C:
locK_84646:
		moveq	#0,d2
		rts
; End of function Animate_RawMultiDelayFlipX


; =============== S U B R O U T I N E =======================================


Animate_RawMultiDelayFlipY:
		movea.l	$30(a0),a1
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locK_84684
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#2,d0
		move.b	d0,anim_frame(a0)
		moveq	#0,d1
		move.b	(a1,d0.w),d1
		bmi.w	locK_845CC
		bclr	#6,d1
		beq.s	locK_84676
		bchg	#1,render_flags(a0)
; loc3_52E6C:
locK_84676:
		move.b	d1,mapping_frame(a0)
		move.b	1(a1,d0.w),anim_frame_timer(a0)
		moveq	#1,d2
		rts
; ---------------------------------------------------------------------------
; loc3_52E7A:
locK_84684:
		moveq	#0,d2
		rts
; End of function Animate_RawMultiDelayFlipY

	if ~~Sonic3_Alone
; =============== S U B R O U T I N E =======================================


Animate_Raw2MultiDelay:
		movea.l	$30(a0),a1

Animate_Raw2NoSSTMultiDelay:
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locK_846BA
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.w	#2,d0
		move.b	d0,anim_frame(a0)
		lea	(a1,d0.w),a2
		moveq	#0,d1
		move.b	(a2)+,d1
		cmpi.b	#-1,d1
		beq.s	locK_846BE
		move.b	d1,mapping_frame(a0)
		move.b	1(a1,d0.w),anim_frame_timer(a0)
		moveq	#1,d2
		rts
; ---------------------------------------------------------------------------

locK_846BA:
		moveq	#0,d2
		rts
; ---------------------------------------------------------------------------

locK_846BE:
		move.b	(a2)+,d1
		neg.b	d1
		jsr	offK_846CC-4(pc,d1.w)
		clr.b	anim_frame(a0)
		rts
; End of function Animate_Raw2MultiDelay

offK_846CC:
		bra.w	locK_846E4
; ---------------------------------------------------------------------------
		bra.w	locK_846D8
; ---------------------------------------------------------------------------
		bra.w	locK_846F2
; ---------------------------------------------------------------------------

locK_846D8:
		move.b	(a2)+,d1
		ext.w	d1
		lea	(a1,d1.w),a1
		move.l	a1,$30(a0)

locK_846E4:
		move.b	(a1),mapping_frame(a0)
		move.b	1(a1),anim_frame_timer(a0)
		moveq	#-1,d2
		rts
; ---------------------------------------------------------------------------

locK_846F2:
		clr.b	anim_frame_timer(a0)
		movea.l	$34(a0),a1
		jsr	(a1)
		moveq	#-1,d2
		rts
	endif

; =============== S U B R O U T I N E =======================================


Animate_RawGetFaster:
		movea.l	$30(a0),a1
		bset	#5,$38(a0)
		bne.s	locK_84714
		move.b	(a1),$2E(a0)
		clr.b	$2F(a0)
; loc3_52E92:
locK_84714:
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locK_8474C
		move.b	$2E(a0),d2
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.b	#1,d0
		move.b	2(a1,d0.w),d1
		bpl.s	locK_8473C
		moveq	#0,d0
		move.b	2(a1),d1
		tst.b	d2
		beq.s	locK_84750
		subq.b	#1,d2
		move.b	d2,$2E(a0)
; loc3_52EBA:
locK_8473C:
		move.b	d0,anim_frame(a0)
		move.b	d1,mapping_frame(a0)
		move.b	d2,anim_frame_timer(a0)
		moveq	#1,d2
		rts
; ---------------------------------------------------------------------------
; loc3_52ECA:
locK_8474C:
		moveq	#0,d2
		rts
; ---------------------------------------------------------------------------
; loc3_52ECE:
locK_84750:
		move.b	d0,anim_frame(a0)
		move.b	d1,mapping_frame(a0)
		move.b	d2,anim_frame_timer(a0)
		move.b	$2F(a0),d0
		addq.b	#1,d0
		move.b	d0,$2F(a0)
		cmp.b	1(a1),d0
		blo.s	locK_8477C
		bclr	#5,$38(a0)
		clr.b	$2F(a0)
		movea.l	$34(a0),a2
		jsr	(a2)
; loc3_52EFA:
locK_8477C:
		moveq	#-1,d2
		rts
; End of function Animate_RawGetFaster

; ---------------------------------------------------------------------------

Animate_RawGetSlower:
		movea.l	$30(a0),a1
		bset	#5,$38(a0)
		bne.s	locK_84790
		clr.w	$2E(a0)
; loc3_52F0E:
locK_84790:
		subq.b	#1,anim_frame_timer(a0)
		bpl.s	locretK_847C4
		move.b	$2E(a0),d2
		moveq	#0,d0
		move.b	anim_frame(a0),d0
		addq.b	#1,d0
		move.b	1(a1,d0.w),d1
		bpl.s	locK_847B0
		moveq	#0,d0
		move.b	1(a1),d1
		addq.b	#1,d2
; loc3_52F2E:
locK_847B0:
		move.b	d0,anim_frame(a0)
		move.b	d1,mapping_frame(a0)
		move.b	d2,anim_frame_timer(a0)
		cmp.b	(a1),d2
		bhs.s	locK_847C6
		move.b	d2,$2E(a0)
; locret3_52F42:
locretK_847C4:
		rts
; ---------------------------------------------------------------------------
; loc3_52F44:
locK_847C6:
		move.b	$2F(a0),d0
		addq.b	#1,d0
		move.b	d0,$2F(a0)
		cmp.b	1(a1),d0
		blo.s	locretK_847C4
		bclr	#5,$38(a0)
		clr.b	$2F(a0)
		movea.l	$34(a0),a2
		jmp	(a2)