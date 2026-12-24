
; =============== S U B R O U T I N E =======================================


Pal_FadeFromBlack:
		move.w	#$40-1,(Palette_fade_info).w
		jsr	Pal_FillBlack(pc)
		move.w	#$15,d4
; loc3_3284:
locK_3AFE:
		move.b	#VInt_ID_12,(V_int_routine).w
		bsr.w	Wait_VSync
		bsr.s	Pal_FromBlack
		bsr.w	Process_Nem_Queue_Init
		dbf	d4,locK_3AFE
		rts
; End of function Pal_FadeFromBlack


; =============== S U B R O U T I N E =======================================


Pal_FromBlack:
		moveq	#0,d0
		lea	(Normal_palette).w,a0
		lea	(Target_palette).w,a1
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		adda.w	d0,a1
		move.b	(Palette_fade_count).w,d0
; loc3_32B0:
locK_3B2A:
		bsr.s	Pal_AddColor
		dbf	d0,locK_3B2A
		tst.b	(Water_flag).w
		beq.s	locretK_3B52
		moveq	#0,d0
		lea	(Water_palette).w,a0
		lea	(Target_water_palette).w,a1
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		adda.w	d0,a1
		move.b	(Palette_fade_count).w,d0
; loc3_32D2:
locK_3B4C:
		bsr.s	Pal_AddColor
		dbf	d0,locK_3B4C
; locret3_32D8:
locretK_3B52:
		rts
; End of function Pal_FromBlack


; =============== S U B R O U T I N E =======================================


Pal_AddColor:
		move.w	(a1)+,d2
		move.w	(a0),d3
		cmp.w	d2,d3
		beq.s	locK_3B7C
		move.w	d3,d1
		addi.w	#$200,d1
		cmp.w	d2,d1
		bhi.s	locK_3B6A
		move.w	d1,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_32F0:
locK_3B6A:
		move.w	d3,d1
		addi.w	#$20,d1
		cmp.w	d2,d1
		bhi.s	locK_3B78
		move.w	d1,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_32FE:
locK_3B78:
		addq.w	#2,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_3302:
locK_3B7C:
		addq.w	#2,a0
		rts
; End of function Pal_AddColor


; =============== S U B R O U T I N E =======================================


Pal_FillBlack:
	if ~~Sonic3_Alone
		cmpi.w	#$D01,(Current_zone_and_act).w
		beq.w	Pal_FillWhite
		cmpi.w	#$1701,(Current_zone_and_act).w
		beq.w	Pal_FillWhite				; If one of either Sky Sanctuary Knuckles level or the Super Emerald special stage arena, branch
	endif
		moveq	#0,d0
		lea	(Normal_palette).w,a0
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		moveq	#0,d1
		move.b	(Palette_fade_count).w,d0
; loc3_3318:
locK_3BA6:
		move.w	d1,(a0)+
		tst.b	(Water_flag).w
		beq.s	locK_3BB2
		move.w	d1,(Water_palette-Normal_palette)-2(a0)
; loc3_3324:
locK_3BB2:
		dbf	d0,locK_3BA6
		rts
; End of function Pal_FillBlack


; =============== S U B R O U T I N E =======================================


Animate_Palette:
		tst.w	(Palette_fade_timer).w
	if Sonic3_Alone
		beq.s	locK_3BDC
		subq.w	#1,(Palette_fade_timer).w
		bra.w	Pal_FromBlack
	else
		bmi.s	locretK_3BE2
		beq.s	locK_3BDC
		subq.w	#1,(Palette_fade_timer).w
		cmpi.w	#$D01,(Current_zone_and_act).w
		beq.w	Pal_FromWhite
		cmpi.w	#$1701,(Current_zone_and_act).w
		beq.w	Pal_FromWhite
		bra.w	Pal_FromBlack
	endif
; ---------------------------------------------------------------------------
; loc3_3338:
locK_3BDC:
		jmp	(AnPal_Load).l
; ---------------------------------------------------------------------------
	if ~~Sonic3_Alone
locretK_3BE2:
		rts
	endif
; End of function Animate_Palette


; =============== S U B R O U T I N E =======================================


Pal_FadeToBlack:
		move.w	#$40-1,(Palette_fade_info).w
		move.w	#$15,d4
; loc3_3348:
locK_3BEE:
		move.b	#VInt_ID_12,(V_int_routine).w
		bsr.w	Wait_VSync
		bsr.s	Pal_ToBlack
		bsr.w	Process_Nem_Queue_Init
		dbf	d4,locK_3BEE
		rts
; End of function Pal_FadeToBlack


; =============== S U B R O U T I N E =======================================


Pal_ToBlack:
		moveq	#0,d0
		lea	(Normal_palette).w,a0
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		move.b	(Palette_fade_count).w,d0
; loc3_336E:
locK_3C14:
		bsr.s	Pal_DecColor
		dbf	d0,locK_3C14
		moveq	#0,d0
		lea	(Water_palette).w,a0
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		move.b	(Palette_fade_count).w,d0
; loc3_3384:
locK_3C2A:
		bsr.s	Pal_DecColor
		dbf	d0,locK_3C2A
		rts
; End of function Pal_ToBlack


; =============== S U B R O U T I N E =======================================


Pal_DecColor:
		move.w	(a0),d2
		beq.s	locK_3C5E
		move.w	d2,d1
		andi.w	#$E,d1
		beq.s	locK_3C42
		subq.w	#2,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_339C:
locK_3C42:
		move.w	d2,d1
		andi.w	#$E0,d1
		beq.s	locK_3C50
		subi.w	#$20,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_33AA:
locK_3C50:
		move.w	d2,d1
		andi.w	#$E00,d1
		beq.s	locK_3C5E
		subi.w	#$200,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_33B8:
locK_3C5E:
		addq.w	#2,a0
		rts
; End of function Pal_DecColor


; =============== S U B R O U T I N E =======================================

	if ~~Sonic3_Alone
Pal_FillWhite:
		moveq	#0,d0
		lea	(Normal_palette).w,a0
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		move.w	#$EEE,d1
		move.b	(Palette_fade_count).w,d0

locK_3C76:
		move.w	d1,(a0)+
		dbf	d0,locK_3C76
		clr.w	(Pal_fade_delay2).w
		rts
; End of function Pal_FillWhite
	endif

; =============== S U B R O U T I N E =======================================


Pal_FadeFromWhite:
		move.w	#$40-1,(Palette_fade_info).w
	if Sonic3_Alone
		moveq	#0,d0
		lea	(Normal_palette).w,a0
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		move.w	#$EEE,d1
		move.b	(Palette_fade_count).w,d0

loc3_33D6:
		move.w	d1,(a0)+
		dbf	d0,loc3_33D6
	else
		bsr.s	Pal_FillWhite
	endif
		move.w	#$15,d4
; loc3_33E0:
locK_3C8E:
		move.b	#VInt_ID_12,(V_int_routine).w
		bsr.w	Wait_VSync
		bsr.s	Pal_FromWhite
		bsr.w	Process_Nem_Queue_Init
		dbf	d4,locK_3C8E
		rts
; End of function Pal_FadeFromWhite


; =============== S U B R O U T I N E =======================================


Pal_FromWhite:
	if ~~Sonic3_Alone
		subq.w	#1,(Pal_fade_delay2).w
		bpl.s	locretK_3CEE
		move.w	#2,(Pal_fade_delay2).w
	endif
		moveq	#0,d0
		lea	(Normal_palette).w,a0
		lea	(Target_palette).w,a1
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		adda.w	d0,a1
		move.b	(Palette_fade_count).w,d0
; loc3_340C:
locK_3CC6:
		bsr.s	Pal_DecColor2
		dbf	d0,locK_3CC6
		tst.b	(Water_flag).w
		beq.s	locretK_3CEE
		moveq	#0,d0
		lea	(Water_palette).w,a0
		lea	(Target_water_palette).w,a1
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		adda.w	d0,a1
		move.b	(Palette_fade_count).w,d0
; loc3_342E:
locK_3CE8:
		bsr.s	Pal_DecColor2
		dbf	d0,locK_3CE8
; locret3_3434:
locretK_3CEE:
		rts
; End of function Pal_FromWhite


; =============== S U B R O U T I N E =======================================


Pal_DecColor2:
	if Sonic3_Alone
		move.w	(a1)+,d2
		move.w	(a0),d3
		cmp.w	d2,d3
		beq.s	loc3_3462
		move.w	d3,d1
		subi.w	#$200,d1
		bcs.s	loc3_344E
		cmp.w	d2,d1
		bcs.s	loc3_344E
		move.w	d1,(a0)+
		rts
; ---------------------------------------------------------------------------

loc3_344E:
		move.w	d3,d1
		subi.w	#$20,d1
		bcs.s	loc3_345E
		cmp.w	d2,d1
		bcs.s	loc3_345E
		move.w	d1,(a0)+
		rts
; ---------------------------------------------------------------------------

loc3_345E:
		subq.w	#2,(a0)+
		rts
; ---------------------------------------------------------------------------

loc3_3462:
		addq.w	#2,a0
		rts
	else
		move.b	(a1)+,d2
		andi.b	#$E,d2
		move.b	(a0),d3
		andi.b	#$E,d3
		cmp.b	d2,d3
		bls.s	locK_3D02
		subq.b	#2,d3

locK_3D02:
		move.b	d3,(a0)+
		move.b	(a1)+,d1
		move.b	d1,d2
		andi.b	#$E0,d1
		move.b	(a0),d3
		move.b	d3,d5
		andi.b	#$E0,d3
		cmp.b	d1,d3
		bls.s	locK_3D1C
		subi.b	#$20,d3

locK_3D1C:
		andi.b	#$E,d2
		andi.b	#$E,d5
		cmp.b	d2,d5
		bls.s	locK_3D2A
		subq.b	#2,d5

locK_3D2A:
		or.b	d5,d3
		move.b	d3,(a0)+
		rts
	endif
; End of function Pal_DecColor2


; =============== S U B R O U T I N E =======================================


Pal_FadeToWhite:
		move.w	#$40-1,(Palette_fade_info).w
		move.w	#$15,d4
; loc3_3470:
locK_3D3A:
		move.b	#VInt_ID_12,(V_int_routine).w
		bsr.w	Wait_VSync
		bsr.s	Pal_ToWhite
		bsr.w	Process_Nem_Queue_Init
		dbf	d4,locK_3D3A
		rts
; End of function Pal_FadeToWhite


; =============== S U B R O U T I N E =======================================


Pal_ToWhite:
		moveq	#0,d0
		lea	(Normal_palette).w,a0
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		move.b	(Palette_fade_count).w,d0
; loc3_3496:
locK_3D60:
		bsr.s	Pal_AddColor2
		dbf	d0,locK_3D60
		moveq	#0,d0
		lea	(Water_palette).w,a0
		move.b	(Palette_fade_info).w,d0
		adda.w	d0,a0
		move.b	(Palette_fade_count).w,d0
; loc3_34AC:
locK_3D76:
		bsr.s	Pal_AddColor2
		dbf	d0,locK_3D76
		rts
; End of function Pal_ToWhite


; =============== S U B R O U T I N E =======================================


Pal_AddColor2:
		move.w	(a0),d2
		cmpi.w	#$EEE,d2
		beq.s	locK_3DBA
		move.w	d2,d1
		andi.w	#$E,d1
		cmpi.w	#$E,d1
		beq.s	locK_3D96
		addq.w	#2,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_34CC:
locK_3D96:
		move.w	d2,d1
		andi.w	#$E0,d1
		cmpi.w	#$E0,d1
		beq.s	locK_3DA8
		addi.w	#$20,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_34DE:
locK_3DA8:
		move.w	d2,d1
		andi.w	#$E00,d1
		cmpi.w	#$E00,d1
		beq.s	locK_3DBA
		addi.w	#$200,(a0)+
		rts
; ---------------------------------------------------------------------------
; loc3_34F0:
locK_3DBA:
		addq.w	#2,a0
		rts
; End of function Pal_AddColor2