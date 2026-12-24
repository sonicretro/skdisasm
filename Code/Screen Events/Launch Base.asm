; ---------------------------------------------------------------------------

LBZ1_ScreenInit:
		move.w	4(a3),d0
		subi.w	#$76,d0
		move.w	d0,$70(a3)
		move.w	d0,$74(a3)
		move.w	d0,$78(a3)
		move.w	d0,$7C(a3)
		movea.w	$48(a3),a1
		movea.w	$4C(a3),a5
		move.b	$79(a1),$79(a5)
		move.b	#$DB,$79(a1)
		jsr	LBZ1_RotateChunks(pc)
		lea	(HScroll_table+$148).w,a1
		moveq	#$E-1,d0

locK_53ECC:
		clr.l	(a1)+		; Clear VScroll
		dbf	d0,locK_53ECC
		jsr	LBZ1_EventVScroll(pc)
		lea	(HScroll_table+$100).w,a1
		moveq	#$C-1,d0

locK_53EDC:
		move.w	(a1)+,d1
		and.w	(Camera_Y_pos_mask).w,d1
		move.w	d1,(a1)+	; Set up tile offsets for VScroll array
		dbf	d0,locK_53EDC
		cmpi.w	#3,(Player_mode).w
		beq.s	locK_53F06
		cmpi.w	#$3B60,(Camera_X_pos).w	; Skip this if Knuckles
		blo.s	locK_53F0A
		jsr	(AllocateObject).l
		bne.s	locK_53F06
		move.l	#Obj_LBZ1InvisibleBarrier,(a1)

locK_53F06:
		jsr	LBZ1_ModEndingLayout(pc)

locK_53F0A:
		move.w	(Player_1+x_pos).w,d0
		move.w	(Player_1+y_pos).w,d1
		moveq	#0,d2
		jsr	(LBZ1_CheckLayoutMod).l
		jsr	Reset_TileOffsetPositionActual(pc)
		jmp	Refresh_PlaneFull(pc)
; ---------------------------------------------------------------------------

LBZ1_ScreenEvent:
		move.w	(Screen_shake_offset).w,d0
		add.w	d0,(Camera_Y_pos_copy).w
		jsr	LBZ1_KnuxLevelSizeAdjust(pc)
		cmpi.w	#$55,(Events_fg_4).w
		bne.s	locK_53F6A
		clr.w	(Events_fg_4).w
		cmpi.w	#3,(Player_mode).w
		beq.s	locK_53F50
		movea.w	8(a3),a1
		move.b	#$DA,$7D(a1)		; Changes the chunk where the boss appears
		jmp	Refresh_PlaneScreenDirect(pc)
; ---------------------------------------------------------------------------

locK_53F50:
		movea.w	$4C(a3),a1
		move.b	$78(a1),d0
		movea.w	$50(a3),a1
		lea	$78(a1),a1
		move.b	d0,(a1)+		; Changes all the chunks where the boss appears in Knuckles' stage
		move.b	d0,(a1)+
		move.b	d0,(a1)+
		jmp	Refresh_PlaneScreenDirect(pc)
; ---------------------------------------------------------------------------

locK_53F6A:
		move.w	(Player_1+x_pos).w,d0	; Normal level operation
		move.w	(Player_1+y_pos).w,d1
		move.w	(Events_bg+$00).w,d2
		bne.s	locK_53F86
		jsr	(LBZ1_CheckLayoutMod).l
		tst.w	d3
		bmi.s	locK_53FE2
		jmp	Refresh_PlaneScreenDirect(pc)	; Refresh screen when a layout mod is made
; ---------------------------------------------------------------------------

locK_53F86:
		lea	(LBZ1_LayoutModExitRange-4).l,a1		; If already in a layout
		adda.w	d2,a1
		cmp.w	(a1)+,d0
		blo.s	locK_53F98
		cmp.w	(a1)+,d0
		bhi.s	locK_53F98
		bra.s	locK_53FE2
; ---------------------------------------------------------------------------

locK_53F98:
		clr.w	(Events_bg+$00).w
		lsr.w	#1,d2
		jsr	locK_53FA6-2(pc,d2.w)
		jmp	Refresh_PlaneScreenDirect(pc)
; ---------------------------------------------------------------------------

locK_53FA6:
		bra.s	LBZ1_LayoutExitMod1
; ---------------------------------------------------------------------------
		bra.s	LBZ1_LayoutExitMod2
; ---------------------------------------------------------------------------
		bra.s	LBZ1_LayoutExitMod3
; ---------------------------------------------------------------------------
		bra.s	LBZ1_LayoutExitMod4
; ---------------------------------------------------------------------------

LBZ1_LayoutExitMod1:
		movea.w	(a3),a5
		lea	$88(a5),a5
		jmp	(LBZ1_DoMod1).l
; ---------------------------------------------------------------------------

LBZ1_LayoutExitMod2:
		movea.w	$24(a3),a5
		lea	$8A(a5),a5
		jmp	(LBZ1_DoMod2).l
; ---------------------------------------------------------------------------

LBZ1_LayoutExitMod3:
		movea.w	(a3),a5
		lea	$98(a5),a5
		jmp	(LBZ1_DoMod3).l
; ---------------------------------------------------------------------------

LBZ1_LayoutExitMod4:
		movea.w	$30(a3),a5
		lea	$9A(a5),a5
		jmp	(LBZ1_DoMod4).l
; ---------------------------------------------------------------------------

locK_53FE2:
		jsr	LBZ1_EventVScroll(pc)		; Do the vscroll deformation, if necessary
		lea	(LBZ1_FGVScrollArray).l,a4
		lea	(HScroll_table+$100).w,a5
		moveq	#$F,d6
		moveq	#$C,d5
		jmp	DrawTilesVDeform(pc)

; =============== S U B R O U T I N E =======================================


LBZ1_EventVScroll:
		tst.w	(Events_fg_4).w
		beq.w	locK_540AC
		bpl.s	locK_5401C
		move.w	#1,(Events_fg_4).w
		move.w	#4,(Special_V_int_routine).w
		jsr	(AllocateObject).l
		bne.s	locK_5401C
		move.l	#Obj_LBZ1InvisibleBarrier,(a1)

locK_5401C:
		lea	(HScroll_table+$14C).w,a1
		lea	(LBZ1_CollapseScrollSpeed).l,a5
		move.l	$2C(a1),d0
		addi.l	#$100,$2C(a1)
		move.w	$30(a1),d1
		addq.w	#1,$30(a1)
		asr.w	#6,d1
		moveq	#$A,d2
		moveq	#$A-1,d3

locK_54040:
		addq.w	#2,d1
		andi.w	#$E,d1
		move.w	(a5,d1.w),d4
		ext.l	d4
		lsl.l	#4,d4
		move.l	(a1),d5
		sub.l	d4,d5
		sub.l	d0,d5
		swap	d5
		cmpi.w	#-$300,d5
		bgt.s	locK_54062
		move.w	#-$300,d5
		subq.w	#1,d2

locK_54062:
		swap	d5
		move.l	d5,(a1)+
		dbf	d3,locK_54040
		move.w	(Level_frame_counter).w,d0
		subq.w	#1,d0
		andi.w	#$F,d0
		bne.s	locK_54082
		tst.w	d2
		beq.s	locK_54082
		moveq	#signextendB(sfx_BigRumble),d0
		jsr	(Play_SFX).l

locK_54082:
		tst.w	d2
		bne.s	locK_540AC
		clr.w	(Screen_shake_flag).w
		clr.w	(Events_fg_4).w
		move.w	#$C,(Special_V_int_routine).w
		jsr	LBZ1_ModEndingLayout(pc)
		lea	(HScroll_table+$148).w,a1
		moveq	#$E-1,d0

locK_5409E:
		clr.l	(a1)+
		dbf	d0,locK_5409E
		moveq	#signextendB(sfx_Crash),d0
		jsr	(Play_SFX).l

locK_540AC:
		lea	(HScroll_table+$100).w,a1
		lea	(HScroll_table+$130).w,a4
		lea	(HScroll_table+$148).w,a5
		move.w	(Camera_Y_pos_copy).w,d0
		moveq	#$C-1,d1

locK_540BE:
		move.w	(a5),d2
		add.w	d0,d2
		move.w	d2,(a1)
		move.w	d2,(a4)+
		addq.w	#4,a1
		addq.w	#4,a5
		dbf	d1,locK_540BE
		rts
; End of function LBZ1_EventVScroll


; =============== S U B R O U T I N E =======================================


LBZ1_ModEndingLayout:
		movea.w	(a3),a1			; This ensures that when Sonic starts from the lamppost before the boss the building behind him disappears
		lea	$74(a1),a1			; It also doubles as the layout used by Knuckles in his version of the level
		move.w	-8(a3),d0
		subq.w	#4,d0
		moveq	#$C-1,d1

locK_540DE:
		clr.l	(a1)+
		adda.w	d0,a1
		dbf	d1,locK_540DE
		movea.w	(a3),a5
		lea	$98(a5),a5
		movea.w	$24(a3),a1
		lea	$74(a1),a1
		move.w	-8(a3),d0
		subq.w	#4,d0
		moveq	#3-1,d1

locK_540FC:
		move.l	(a5)+,(a1)+
		adda.w	d0,a5
		adda.w	d0,a1
		dbf	d1,locK_540FC
		st	(Events_bg+$02).w		; Disable the layout modding for this area (layoutmod3)
		rts
; End of function LBZ1_ModEndingLayout


; =============== S U B R O U T I N E =======================================


LBZ1_KnuxLevelSizeAdjust:
		cmpi.w	#3,(Player_mode).w
		bne.s	locretK_54144		; Only do this if playing as Knuckles
		move.w	(Player_1+x_pos).w,d0
		cmpi.w	#$37C0,d0			; Basically this adjusts the top of the screen for Knuckles when he approaches the end of the level
		blo.s	locretK_54144
		cmpi.w	#$3800,d0
		bhi.s	locretK_54144
		move.w	(Player_1+y_pos).w,d0
		cmpi.w	#$600,d0
		blo.s	locretK_54144
		cmpi.w	#$680,d0
		bhi.s	locretK_54144
		moveq	#0,d1
		cmpi.w	#$640,d0
		bhs.s	locK_54140
		move.w	#$40C,d1

locK_54140:
		move.w	d1,(Camera_min_Y_pos).w

locretK_54144:
		rts
; End of function LBZ1_KnuxLevelSizeAdjust


; =============== S U B R O U T I N E =======================================


LBZ1_RotateChunks:
		moveq	#$18-1,d2

locK_54148:
		lea	($FF6E00).l,a1
		lea	-2(a1),a5
		move.w	(a5),d0
		moveq	#$3F-1,d1

locK_54156:
		move.w	-(a5),-(a1)
		dbf	d1,locK_54156
		move.w	d0,(a5)
		dbf	d2,locK_54148
		rts
; End of function LBZ1_RotateChunks

; ---------------------------------------------------------------------------

Obj_LBZ1InvisibleBarrier:
		cmpi.w	#$3D80,(Camera_X_pos).w
		blo.s	locK_54172
		jmp	(Delete_Current_Sprite).l
; ---------------------------------------------------------------------------

locK_54172:
		move.w	#$3BC0,d4
		move.w	d4,x_pos(a0)
		move.w	#$100,y_pos(a0)
		move.b	#128/2,width_pixels(a0)
		bset	#7,status(a0)
		moveq	#$4B,d1
		move.w	#$100,d2
		move.w	#$100,d3
		jmp	(SolidObjectFull2).l
; ---------------------------------------------------------------------------

LBZ1_BackgroundInit:
		cmpi.w	#3,(Player_mode).w
		bne.s	locK_541C6
		movea.w	(a3),a1			; Get rid of the Death Egg portion of the BG while playing as Knuckles. For obvious reasons.
		addq.w	#2,a1
		move.b	#$E4,(a1)+
		move.b	#$E6,(a1)+
		move.b	#$E0,(a1)+
		movea.w	4(a3),a1
		addq.w	#2,a1
		move.b	#$EC,(a1)+
		move.b	#$EE,(a1)+
		move.b	#$E8,(a1)+

locK_541C6:
		jsr	(LBZ1_Deform).l
		jsr	Reset_TileOffsetPositionEff(pc)
		move.w	d2,(HScroll_table+$002).w
		clr.l	(HScroll_table+$004).w
		lea	LBZ1_BGDrawArray(pc),a4
		lea	(HScroll_table).w,a5
		jsr	Refresh_PlaneTileDeform(pc)
		lea	LBZ1_BGDeformArray(pc),a4
		lea	(HScroll_table+$008).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------

LBZ1_BackgroundEvent:
		move.w	(Events_routine_bg).w,d0
		jmp	LBZ1_BackgroundEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

LBZ1_BackgroundEvent_Index:
		bra.w	LBZ1BGE_Normal
; ---------------------------------------------------------------------------
		bra.w	LBZ1BGE_DoTransition
; ---------------------------------------------------------------------------

LBZ1BGE_Normal:
		tst.w	(Events_fg_5).w
		beq.s	locK_54248
		clr.w	(Events_fg_5).w		; Yeah, normal transition nonsense for the level change
		movem.l	d7-a0/a2-a3,-(sp)
		lea	(LBZ2_128x128_Kos).l,a1
		lea	(RAM_start).l,a2
		jsr	(Queue_Kos).l
		lea	(LBZ2_16x16_Secondary_Kos).l,a1
		lea	(Block_table+$6B8).w,a2
		jsr	(Queue_Kos).l
		lea	(LBZ2_8x8_Secondary_KosM).l,a1
		move.w	#tiles_to_bytes($19D),d2
		jsr	(Queue_Kos_Module).l
		movem.l	(sp)+,d7-a0/a2-a3
		addq.w	#4,(Events_routine_bg).w

locK_54248:
		jsr	(LBZ1_Deform).l
		lea	LBZ1_BGDrawArray(pc),a4
		lea	(HScroll_table).w,a5
		moveq	#$20,d6
		moveq	#2,d5
		jsr	Draw_BG(pc)
		lea	LBZ1_BGDeformArray(pc),a4
		lea	(HScroll_table+$008).w,a5
		jsr	ApplyDeformation(pc)
		lea	(LBZ1_FGVScrollArray).l,a4
		lea	(HScroll_table+$12E).w,a5
		jsr	Apply_FGVScroll(pc)
		jmp	ShakeScreen_Setup(pc)
; ---------------------------------------------------------------------------

LBZ1BGE_DoTransition:
		tst.b	(Kos_modules_left).w
		bne.w	locK_5432E
		move.w	#$601,(Current_zone_and_act).w
		clr.b	(Dynamic_resize_routine).w
		clr.b	(Object_load_routine).w
		clr.b	(Rings_manager_routine).w
		clr.b	(Boss_flag).w
		clr.b	(Respawn_table_keep).w
		jsr	Clear_Switches(pc)
		movem.l	d7-a0/a2-a3,-(sp)
		jsr	(Load_Level).l
		jsr	(LoadSolids).l
		jsr	(CheckLevelForWater).l
		move.w	#$8014,(VDP_control_port).l		; Water in this stage yaaay
		moveq	#PalID_LBZ2,d0
		jsr	(LoadPalette_Immediate).l
		movem.l	(sp)+,d7-a0/a2-a3
		jsr	Adjust_LBZ2Layout(pc)
		move.w	#$3A00,d0
		moveq	#0,d1
		sub.w	d0,(Player_1+x_pos).w
		sub.w	d0,(Player_2+x_pos).w
		jsr	Offset_ObjectsDuringTransition(pc)
		sub.w	d0,(Camera_X_pos).w
		sub.w	d0,(Camera_X_pos_copy).w
		sub.w	d0,(Camera_min_X_pos).w
		sub.w	d0,(Camera_max_X_pos).w
		jsr	Reset_TileOffsetPositionActual(pc)
		clr.l	(Events_bg+$00).w
		clr.l	(Events_bg+$14).w
		clr.w	(_unkEEA0).w
		clr.w	(Event_LBZ2_DeathEgg).w
		clr.w	(Events_fg_3).w
		move.w	#$40,(Events_bg+$10).w
		cmpi.w	#$540,(Camera_Y_pos).w
		blo.s	locK_5431C
		neg.w	(Events_bg+$10).w

locK_5431C:
		movem.l	d7-a0/a2-a3,-(sp)
		jsr	(sub_2807A).l				; Start LBZ2 tile animation
		movem.l	(sp)+,d7-a0/a2-a3
		clr.w	(Events_routine_bg).w

locK_5432E:
		lea	LBZ1_BGDeformArray(pc),a4
		lea	(HScroll_table+$008).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------
LBZ1_BGDrawArray:
		dc.w    $D0, $7FFF
LBZ1_BGDeformArray:
		dc.w    $D0,   $18,     8,     8, $7FFF
; ---------------------------------------------------------------------------

LBZ2_ScreenInit:
		jsr	Adjust_LBZ2Layout(pc)
		move.w	#4,(Events_routine_fg).w
		clr.l	(Events_bg+$14).w
		clr.w	(_unkEEA0).w
		clr.w	(Event_LBZ2_DeathEgg).w
		clr.w	(Events_fg_3).w
		bsr.s	LBZ2_LayoutMod
		jsr	Reset_TileOffsetPositionActual(pc)
		jmp	Refresh_PlaneFull(pc)
; ---------------------------------------------------------------------------

LBZ2_ScreenEvent:
		move.w	(Screen_shake_offset).w,d0
		add.w	d0,(Camera_Y_pos_copy).w
		move.w	(Events_routine_fg).w,d0
		jmp	LBZ2_ScreenEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

LBZ2_ScreenEvent_Index:
		bra.w	LBZ2SE_FromTransition
; ---------------------------------------------------------------------------
		bra.w	LBZ2SE_Normal
; ---------------------------------------------------------------------------

LBZ2SE_FromTransition:
		cmpi.w	#3,(Player_mode).w		; Only run when going from transition, of course
		beq.s	locK_543C2				; Knuckles adjusts the layout immediately.
		cmpi.w	#$60A,(Player_1+x_pos).w
		blo.s	locK_5439E
		bsr.s	LBZ2_LayoutMod
		addq.w	#4,(Events_routine_fg).w
		jmp	Refresh_PlaneScreenDirect(pc)
; ---------------------------------------------------------------------------

locK_5439E:
		jmp	DrawTilesAsYouMove(pc)

; =============== S U B R O U T I N E =======================================


LBZ2_LayoutMod:
		movea.w	(a3),a5			; Thankfully, this is the only one in the whole level
		lea	$94(a5),a5
		movea.w	(a3),a1
		addq.w	#6,a1
		move.w	-8(a3),d0
		subq.w	#6,d0
		moveq	#6-1,d1

locK_543B4:
		move.l	(a5)+,(a1)+
		move.w	(a5)+,(a1)+
		adda.w	d0,a5
		adda.w	d0,a1
		dbf	d1,locK_543B4
		rts
; End of function LBZ2_LayoutMod

; ---------------------------------------------------------------------------

locK_543C2:
		bsr.s	LBZ2_LayoutMod
		addq.w	#4,(Events_routine_fg).w

LBZ2SE_Normal:
		jmp	DrawTilesAsYouMove(pc)		; Remarkably straightforward

; =============== S U B R O U T I N E =======================================


Adjust_LBZ2Layout:
		movea.w	(Level_layout_main+$48).w,a1
		movea.w	(Level_layout_main+$4C).w,a5
		move.b	5(a1),5(a5)
		move.b	#$DB,5(a1)
		jsr	LBZ1_RotateChunks(pc)
		movea.w	(Level_layout_main+$4C).w,a1
		move.b	4(a1),d0
		movea.w	(Level_layout_main+$50).w,a1
		addq.w	#4,a1
		move.b	d0,(a1)+
		move.b	d0,(a1)+
		move.b	d0,(a1)+
		movea.w	(Level_layout_main+$1C).w,a1
		move.b	#$58,$8A(a1)
		movea.w	(Level_layout_main+$20).w,a1
		move.b	#$55,$8A(a1)
		rts
; End of function Adjust_LBZ2Layout

; ---------------------------------------------------------------------------

LBZ2_BackgroundInit:
		move.w	#8,(Events_routine_bg).w
		jsr	LBZ2_Deform(pc)
		jsr	Reset_TileOffsetPositionEff(pc)
		moveq	#0,d1
		jsr	Refresh_PlaneFull(pc)
		moveq	#$40,d0
		cmp.w	(Events_bg+$10).w,d0
		blt.s	locK_54432
		neg.w	d0
		cmp.w	(Events_bg+$10).w,d0
		bgt.s	locK_54436

locK_54432:
		move.w	d0,(Events_bg+$10).w		; Keep art reloading in range

locK_54436:
		lea	(LBZ2_BGDeformArray).l,a4
		lea	(HScroll_table).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------

LBZ2_BackgroundEvent:
		move.w	(Events_routine_bg).w,d0
		jmp	LBZ2_BackgroundEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

LBZ2_BackgroundEvent_Index:
		bra.w	LBZ2BGE_FromTransition
; ---------------------------------------------------------------------------
		bra.w	LBZ2BGE_Refresh
; ---------------------------------------------------------------------------
		bra.w	LBZ2BGE_Normal
; ---------------------------------------------------------------------------
		bra.w	LBZ2BGE_DeathEgg
; ---------------------------------------------------------------------------
		bra.w	LBZ2BGE_PlatformDetach
; ---------------------------------------------------------------------------
		bra.w	LBZ2BGE_Falling
; ---------------------------------------------------------------------------

LBZ2BGE_FromTransition:
		jsr	LBZ2_Deform(pc)						; This and below are only done when transitioning
		jsr	Reset_TileOffsetPositionEff(pc)
		addi.w	#$E0,d0
		and.w	(Camera_Y_pos_mask).w,d0
		move.w	d0,(Draw_delayed_position).w
		move.w	#$F,(Draw_delayed_rowcount).w
		addq.w	#4,(Events_routine_bg).w
		bra.s	locK_54488
; ---------------------------------------------------------------------------

LBZ2BGE_Refresh:
		jsr	LBZ2_Deform(pc)

locK_54488:
		moveq	#0,d1
		move.w	(Camera_Y_pos_BG_copy).w,d2
		jsr	Draw_PlaneVertBottomUp(pc)
		bpl.s	locK_544A4
		addq.w	#4,(Events_routine_bg).w
		bra.s	locK_544A4
; ---------------------------------------------------------------------------

LBZ2BGE_Normal:
		tst.w	(Events_fg_5).w
		bne.s	locK_544C6		; Wait for flag
		jsr	LBZ2_Deform(pc)

locK_544A4:
		lea	(Camera_Y_pos_BG_copy).w,a6
		lea	(Camera_Y_pos_BG_rounded).w,a5
		moveq	#0,d1
		moveq	#$20,d6
		jsr	Draw_TileRow(pc)
		lea	(LBZ2_BGDeformArray).l,a4
		lea	(HScroll_table).w,a5
		jsr	ApplyDeformation(pc)
		jmp	ShakeScreen_Setup(pc)
; ---------------------------------------------------------------------------

locK_544C6:
		clr.w	(Events_fg_5).w			; Oh boy, NOW the fun begins
		move.w	8(a3),(a3)
		move.w	$C(a3),4(a3)			; Modify the background slightly
		move.w	#$4390,d0
		move.w	d0,(Camera_max_X_pos).w		; X-end is at $4390
		move.w	#$668,d0
		move.w	d0,(Camera_max_Y_pos).w		; Y-end is $668
		move.w	d0,(Camera_target_max_Y_pos).w
		move.w	#$3C,(Events_bg+$0E).w
		move.w	#$1E00,(_unkEEA2).w
		move.l	#$6200,(_unkEE9C).w
		st	(Scroll_lock).w
		st	(Event_LBZ2_DeathEgg).w
		addq.w	#4,(Events_routine_bg).w

LBZ2BGE_DeathEgg:
		tst.w	(Event_LBZ2_DeathEgg).w
		beq.s	locK_5452E
		tst.w	(Screen_shake_flag).w
		bne.s	locK_5451A			; Branch if shaking
		clr.w	(Event_LBZ2_DeathEgg).w
		bra.s	locK_5452E
; ---------------------------------------------------------------------------

locK_5451A:
		move.w	(Level_frame_counter).w,d0
		subq.w	#1,d0
		andi.w	#$F,d0
		bne.s	locK_5452E
		moveq	#signextendB(sfx_DeathEggRiseLoud),d0			; Play Death Egg rumbling sound
		jsr	(Play_SFX).l

locK_5452E:
		tst.w	(Events_fg_5).w
		beq.w	locK_545DE
		jsr	LBZ2_EndFallingAccel(pc)	; When signaled, start the falling of the death egg platform
		tst.w	(_unkEE9C).w
		bpl.w	locK_545DE
		clr.w	(Events_fg_5).w			; When movement starts going negative
		move.w	#$1B,(Draw_delayed_rowcount).w
		move.w	#$10,(Special_V_int_routine).w		; Do the first window copy
		clr.b	(Water_flag).w			; No more water evidently
		addq.w	#4,(Events_routine_bg).w
		bra.w	locK_545DE
; ---------------------------------------------------------------------------

LBZ2BGE_PlatformDetach:
		tst.w	(Special_V_int_routine).w
		bne.s	subK_545DA			; Wait for window copy to finish
		move.w	(Level_frame_counter).w,d0
		andi.w	#3,d0
		bne.s	locK_545AA
		move.w	(Events_bg+$16).w,d0	; Only ever four frames
		cmpi.w	#$28,d0
		blo.s	locK_545A4
		clr.w	(Events_bg+$16).w		; When scroll A has scrolled off screen
		move.w	#$18,(Special_V_int_routine).w	; Use the next Special VInt function to restore the entire platform
		movea.w	$2A(a3),a1
		lea	$87(a1),a1
		clr.b	(a1)
		clr.b	1(a1)
		clr.b	2(a1)				; Furthermore, clear the entire level layout at $580 Y, $4380 X (3 chunks long, 2 chunks high)
		adda.w	-$A(a3),a1
		clr.b	(a1)+
		clr.b	(a1)+
		clr.b	(a1)				; This is for when the platform scrolls off screen at the end
		addq.w	#4,(Events_routine_bg).w
		bra.s	LBZ2BGE_Falling
; ---------------------------------------------------------------------------

locK_545A4:
		addq.w	#1,d0
		move.w	d0,(Events_bg+$16).w	; Increment value

locK_545AA:
		bsr.s	subK_545DA
		move.w	(Camera_Y_pos_copy).w,(V_scroll_value).w
		move.w	(Camera_Y_pos_BG_copy).w,(V_scroll_value_BG).w
		move.w	(Events_bg+$16).w,d0
		add.w	d0,(V_scroll_value).w	; Actual vertical scroll is modified by EEE8.
		addq.w	#4,sp
		rts
; ---------------------------------------------------------------------------

LBZ2BGE_Falling:
		tst.w	(Events_fg_5).w
		beq.s	subK_545DA		; Continue Death Egg deformation until signal
		st	(Scroll_lock).w		; Set flag so that camera doesn't follow Sonic
		move.w	(Camera_Y_pos).w,(Camera_Y_pos_copy).w		; Scroll screen upwards
		subq.w	#2,(Camera_Y_pos).w
		rts

; =============== S U B R O U T I N E =======================================


subK_545DA:
		jsr	LBZ2_EndFallingAccel(pc)

locK_545DE:
		jsr	LBZ2_DeathEggMoveScreen(pc)
		jsr	LBZ2_DeathEggDeform(pc)
		lea	(Camera_Y_pos_BG_copy).w,a6
		lea	(Camera_Y_pos_BG_rounded).w,a5
		moveq	#0,d1
		moveq	#$20,d6
		jsr	Draw_TileRow(pc)
		lea	(LBZ2_DEBGDeformArray).l,a4
		lea	(HScroll_table).w,a5
		jsr	ApplyDeformation(pc)
		jmp	ShakeScreen_Setup(pc)
; End of function subK_545DA


; =============== S U B R O U T I N E =======================================


LBZ2_Deform:
		move.w	(Camera_Y_pos_copy).w,d0			; Oh hey, it's more waterline fun, wasn't this just so interesting the first time
		move.w	(Screen_shake_offset).w,d3
		sub.w	d3,d0
		subi.w	#$5F0,d0
		move.w	d0,d1
		swap	d0
		clr.w	d0
		asr.l	#1,d0
		move.l	d0,d2
		asr.l	#3,d2
		sub.l	d2,d0
		asr.l	#2,d2
		sub.l	d2,d0
		swap	d0
		move.w	d0,d2
		addi.w	#$2C0,d0
		add.w	d3,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w			; Calculate effective Y position
		sub.w	d1,d2
		move.w	d2,(Events_bg+$10).w			; Water line equilibrium point
		move.w	(Camera_X_pos_copy).w,d0
		swap	d0
		clr.w	d0
		tst.w	d2
		beq.w	locK_546FA					; Equilibrium skips ahead
		move.l	d0,d1
		move.l	d0,d3
		asr.l	#6,d3
		move.l	d3,d4
		asr.l	#3,d4
		sub.l	d4,d3
		moveq	#$20-1,d4
		cmpi.w	#-$40,d2
		bgt.s	locK_5467A
		lea	(HScroll_table+$01E).w,a1	; Above water, no art reloading needed

locK_54662:
		swap	d1
		move.w	d1,(a1)+
		swap	d1
		sub.l	d3,d1
		swap	d1
		move.w	d1,(a1)+
		swap	d1
		sub.l	d3,d1
		dbf	d4,locK_54662
		bra.w	locK_546FA
; ---------------------------------------------------------------------------

locK_5467A:
		lea	(HScroll_table+$11E).w,a1	; Below water

locK_5467E:
		swap	d1
		move.w	d1,-(a1)
		swap	d1
		sub.l	d3,d1
		swap	d1
		move.w	d1,-(a1)
		swap	d1
		sub.l	d3,d1
		dbf	d4,locK_5467E
		cmpi.w	#$40,d2
		bge.s	locK_546FA		; No art reloading needed if out of range
		lea	(HScroll_table+$09E).w,a1
		lea	(a1),a5
		lea	(LBZ_WaterlineScroll_Data).l,a6
		move.w	d2,d1
		bmi.s	locK_546D2
		move.w	d1,d3			; Below water
		neg.w	d3
		addi.w	#$40,d3
		lsl.w	#6,d3
		adda.w	d3,a6
		subq.w	#1,d1
		moveq	#0,d3
		lsr.w	#1,d1
		bcc.s	locK_546C4

locK_546BC:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),(a1)+

locK_546C4:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),(a1)+
		dbf	d1,locK_546BC
		bra.s	locK_546FA
; ---------------------------------------------------------------------------

locK_546D2:
		move.w	d1,d3			; Above water
		addi.w	#$40,d3
		lsl.w	#6,d3
		adda.w	d3,a6
		neg.w	d1
		subq.w	#1,d1
		moveq	#0,d3
		lsr.w	#1,d1
		bcc.s	locK_546EE

locK_546E6:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),-(a1)

locK_546EE:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),-(a1)
		dbf	d1,locK_546E6

locK_546FA:
		lea	(HScroll_table+$1E2).w,a1			; Below the water area moving up (from Knuckles area of course)
		move.l	d0,d1
		asr.l	#1,d1
		move.l	d1,d3
		asr.l	#3,d3
		swap	d1
		move.w	d1,(Camera_X_pos_BG_copy).w		; Effective X
		move.w	d1,-(a1)
		swap	d1
		sub.l	d3,d1
		swap	d1
		move.w	d1,(Events_bg+$12).w		; Art reloading for the bricks in Knuckles' area
		move.w	d1,-(a1)
		swap	d1
		lea	(LBZ2_BGUWDeformRange).l,a5	; This is an array of counters used for deformation sizes underwater.
		sub.l	d3,d1					; Likely because the underwater wavy effect necessitates specifying deformation line-by-line
		moveq	#4,d4

locK_54726:
		sub.l	d3,d1
		swap	d1
		move.w	(a5)+,d5

locK_5472C:
		move.w	d1,-(a1)
		move.w	d1,-(a1)
		move.w	d1,-(a1)
		move.w	d1,-(a1)
		dbf	d5,locK_5472C
		swap	d1
		dbf	d4,locK_54726
		moveq	#$40-1,d3
		tst.w	d2
		bmi.s	locK_54748
		sub.w	d2,d3					; Only perform as much addition line-by-line deformation as needed
		bcs.s	locK_54756

locK_54748:
		swap	d1
		lsr.w	#1,d3
		bcc.s	locK_54750

locK_5474E:
		move.w	d1,-(a1)

locK_54750:
		move.w	d1,-(a1)
		dbf	d3,locK_5474E

locK_54756:
		lea	(HScroll_table).w,a1			; With that over with, we can actually do some normal stuff
		lea	(LBZ2_CloudDeformArray).l,a5
		move.l	d0,d1
		asr.l	#6,d1
		move.l	d1,d3
		move.l	(HScroll_table+$1E2).w,d4
		addi.l	#$E00,(HScroll_table+$1E2).w		; Move clouds
		moveq	#$D-1,d5

locK_54774:
		move.w	(a5)+,d6
		add.l	d4,d1
		swap	d1
		move.w	d1,(a1,d6.w)
		swap	d1
		add.l	d3,d1
		dbf	d5,locK_54774
		move.l	d0,d1			; And now just do the rest of the deformation
		asr.l	#4,d1
		move.l	d1,d3
		asr.l	#1,d3
		lea	(HScroll_table+$01A).w,a1
		swap	d1
		move.w	d1,(a1)+
		swap	d1
		add.l	d3,d1
		swap	d1
		move.w	d1,(a1)+
		tst.w	d2
		bpl.s	locK_547B4		; If below water, just do the full deformation
		moveq	#$40-1,d4
		add.w	d2,d4
		bmi.s	locK_547D2		; If above water far enough that entire waterline shows, skip ahead
		cmpi.w	#$30,d4
		blo.s	locK_547C6
		subi.w	#$30,d4
		bra.s	locK_547B6
; ---------------------------------------------------------------------------

locK_547B4:
		moveq	#$10-1,d4

locK_547B6:
		moveq	#$18-1,d5

locK_547B8:
		move.w	d1,(a1)+		; First $30 pixels have their own deformation
		move.w	d1,(a1)+
		dbf	d5,locK_547B8
		swap	d1
		add.l	d3,d1
		swap	d1

locK_547C6:
		lsr.w	#1,d4			; As do the last $10 pixels
		bcc.s	locK_547CC

locK_547CA:
		move.w	d1,(a1)+

locK_547CC:
		move.w	d1,(a1)+
		dbf	d4,locK_547CA

locK_547D2:
		moveq	#$3F,d0			; And yet, there's more, cause we now have the wavy effects to go!
		sub.w	d2,d0
		bmi.s	locretK_5480A	; If high enough, no waviness needed
		addi.w	#$60,d0			; Otherwise, keep it up
		cmpi.w	#$E0,d0
		blo.s	locK_547E6
		move.w	#$E0-1,d0

locK_547E6:
		lea	(HScroll_table+$1DE).w,a1
		lea	LBZ_WaterWaveArray(pc),a5	; Water wave array
		move.w	(Level_frame_counter).w,d1
		asr.w	#1,d1
		andi.w	#$7E,d1
		adda.w	d1,a5
		lsr.w	#1,d0
		bcc.s	locK_54802

locK_547FE:
		move.w	-(a5),d3
		add.w	d3,-(a1)

locK_54802:
		move.w	-(a5),d3
		add.w	d3,-(a1)
		dbf	d0,locK_547FE

locretK_5480A:
		rts
; End of function LBZ2_Deform


; =============== S U B R O U T I N E =======================================


LBZ2_DeathEggDeform:
		move.w	(Camera_Y_pos_copy).w,d0		; Oh no, I'm not commenting all of this again.
		move.w	(Screen_shake_offset).w,d3
		sub.w	d3,d0
		subi.w	#$5F0,d0
		sub.w	(Events_bg+$02).w,d0
		sub.w	(Events_bg+$06).w,d0
		move.w	d0,d1
		swap	d0
		clr.w	d0
		asr.l	#1,d0
		move.l	d0,d2
		asr.l	#3,d2
		sub.l	d2,d0
		asr.l	#2,d2
		sub.l	d2,d0
		swap	d0
		move.w	d0,d2
		addi.w	#$2C0,d0
		sub.w	(Events_fg_3).w,d0
		add.w	d3,d0
		bpl.s	locK_5485C
		moveq	#0,d3
		move.w	d0,d4

locK_54848:
		addi.w	#$100,d3
		addi.w	#$100,d4
		bmi.s	locK_54848
		cmp.w	(_unkEEA0).w,d3
		blo.s	locK_5485C
		move.w	d3,(_unkEEA0).w

locK_5485C:
		tst.w	(Events_fg_3).w
		bne.s	locK_5486C
		cmpi.w	#$100,d0
		bne.s	locK_5486C
		move.w	d0,(Events_fg_3).w

locK_5486C:
		add.w	(_unkEEA0).w,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w
		tst.w	(_unkEEA0).w
		beq.s	locK_5488A

locK_5487A:
		cmpi.w	#$100,d0
		blo.s	locK_54886
		subi.w	#$100,d0
		bra.s	locK_5487A
; ---------------------------------------------------------------------------

locK_54886:
		move.w	d0,(Camera_Y_pos_BG_copy).w

locK_5488A:
		tst.w	(_unkEE9C).w
		bmi.s	locK_54894
		sub.w	d1,d2
		bpl.s	locK_54898

locK_54894:
		move.w	#$7FFF,d2

locK_54898:
		move.w	d2,(Events_bg+$10).w
		move.w	(Camera_X_pos_copy).w,d0
		swap	d0
		clr.w	d0
		move.l	d0,d1
		move.l	d0,d3
		asr.l	#6,d3
		move.l	d3,d4
		asr.l	#3,d4
		sub.l	d4,d3
		moveq	#$20-1,d4
		lea	(HScroll_table+$0AC).w,a1

locK_548B6:
		swap	d1
		move.w	d1,-(a1)
		swap	d1
		sub.l	d3,d1
		swap	d1
		move.w	d1,-(a1)
		swap	d1
		sub.l	d3,d1
		dbf	d4,locK_548B6
		cmpi.w	#$40,d2
		bge.s	locK_54906
		lea	(HScroll_table+$02C).w,a1
		lea	(a1),a5
		lea	(LBZ_WaterlineScroll_Data).l,a6
		move.w	d2,d1
		move.w	d1,d3
		neg.w	d3
		addi.w	#$40,d3
		lsl.w	#6,d3
		adda.w	d3,a6
		subq.w	#1,d1
		moveq	#0,d3
		lsr.w	#1,d1
		bcc.s	locK_548FA

locK_548F2:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),(a1)+

locK_548FA:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),(a1)+
		dbf	d1,locK_548F2

locK_54906:
		lea	(HScroll_table+$0EC).w,a1
		move.l	d0,d1
		asr.l	#1,d1
		move.l	d1,d3
		asr.l	#3,d3
		moveq	#7-1,d4

locK_54914:
		sub.l	d3,d1
		dbf	d4,locK_54914
		moveq	#$60-1,d3
		sub.w	d2,d3
		bcs.s	locK_5492E
		swap	d1
		lsr.w	#1,d3
		bcc.s	locK_54928

locK_54926:
		move.w	d1,-(a1)

locK_54928:
		move.w	d1,-(a1)
		dbf	d3,locK_54926

locK_5492E:
		lea	(HScroll_table+$00C).w,a1
		lea	(LBZ2_CloudDeformArray).l,a5
		move.l	d0,d1
		asr.l	#6,d1
		move.l	d1,d3
		move.l	(HScroll_table+$1E2).w,d4
		addi.l	#$E00,(HScroll_table+$1E2).w
		moveq	#$D-1,d5

locK_5494C:
		move.w	(a5)+,d6
		add.l	d4,d1
		swap	d1
		move.w	d1,(a1,d6.w)
		swap	d1
		add.l	d3,d1
		dbf	d5,locK_5494C
		lea	(HScroll_table+$010).w,a1
		lea	(HScroll_table).w,a5
		moveq	#4-1,d1

locK_54968:
		move.l	(a1)+,(a5)+
		dbf	d1,locK_54968
		move.l	d0,d1
		asr.l	#4,d1
		move.l	d1,d3
		asr.l	#1,d3
		lea	(HScroll_table+$026).w,a1
		swap	d1
		move.w	d1,(a1)+
		swap	d1
		add.l	d3,d1
		swap	d1
		move.w	d1,(a1)+
		swap	d1
		add.l	d3,d1
		swap	d1
		move.w	d1,(a1)+
		moveq	#$40-1,d0
		sub.w	d2,d0
		addi.w	#$20,d0
		cmpi.w	#$60,d0
		blo.s	locK_549A0
		move.w	#$60-1,d0

locK_549A0:
		lea	(HScroll_table+$0EC).w,a1
		lea	LBZ_WaterWaveArray2(pc),a5
		move.w	(Level_frame_counter).w,d1
		asr.w	#1,d1
		andi.w	#$7E,d1
		adda.w	d1,a5
		lsr.w	#1,d0
		bcc.s	locK_549BC

locK_549B8:
		move.w	-(a5),d3
		add.w	d3,-(a1)

locK_549BC:
		move.w	-(a5),d3
		add.w	d3,-(a1)
		dbf	d0,locK_549B8
		rts
; End of function LBZ2_DeathEggDeform


; =============== S U B R O U T I N E =======================================


LBZ2_DeathEggMoveScreen:
		cmpi.b	#6,(Player_1+routine).w
		bhs.w	locretK_54A92		; If dying, don't bother
		tst.b	(Scroll_lock).w
		beq.s	locK_549FC			; Skip if flag turned off
		move.w	(Player_1+x_pos).w,d0
		sub.w	(Camera_X_pos).w,d0
		subi.w	#$A0,d0
		bcs.s	locK_549E8
		add.w	d0,(Camera_X_pos).w	; Move screen along with player in Robotnik ship

locK_549E8:
		cmpi.w	#$4390,(Camera_X_pos).w
		bhs.s	locK_549F8
		cmpi.w	#$668,(Camera_Y_pos).w
		blo.s	locK_549FC

locK_549F8:
		clr.b	(Scroll_lock).w		; Stop movement when screen edge is reached

locK_549FC:
		tst.w	(Events_bg+$0E).w
		beq.s	locK_54A0A
		subq.w	#1,(Events_bg+$0E).w
		bra.w	locretK_54A92
; ---------------------------------------------------------------------------

locK_54A0A:
		cmpi.w	#$4390,(Camera_X_pos).w
		blo.s	locK_54A1A
		move.w	(Camera_max_X_pos).w,d0
		move.w	d0,(Camera_min_X_pos).w

locK_54A1A:
		cmpi.w	#$668,(Camera_Y_pos).w
		blo.s	locK_54A2A
		move.w	(Camera_max_Y_pos).w,d0
		move.w	d0,(Camera_min_Y_pos).w		; Lock screen when edges are reached

locK_54A2A:
		lea	(Events_bg+$02).w,a1
		moveq	#0,d1
		move.w	(_unkEEA2).w,d1		; Speed of Death Egg movement
		add.l	d1,(a1)
		move.w	(a1),d0
		move.w	d0,d1
		sub.w	8(a1),d0
		move.w	d1,8(a1)
		move.w	#$2200,d1
		tst.b	(Scroll_lock).w
		bne.s	locK_54A50
		move.l	(_unkEE9C).w,d1		; Get BG movement speed if edge of screen is reached

locK_54A50:
		add.l	d1,4(a1)
		move.w	4(a1),d1
		move.w	d1,d2
		sub.w	$A(a1),d1
		move.w	d2,$A(a1)
		tst.b	(Scroll_lock).w
		beq.s	locK_54A74
		movea.w	(Events_bg+$00).w,a5	; If movement is still going
		add.w	d0,$14(a5)			; Add Y movement to screen and Robotnik ship
		add.w	d0,(Camera_Y_pos).w

locK_54A74:
		move.w	(Target_water_level).w,d2
		add.w	d0,d2
		add.w	d1,d2
		cmpi.w	#$F00,d2
		blo.s	locK_54A86
		move.w	#$F80,d2

locK_54A86:
		move.w	d2,(Target_water_level).w
		move.w	d0,(Events_bg+$14).w
		add.w	d1,(Events_bg+$14).w

locretK_54A92:
		rts
; End of function LBZ2_DeathEggMoveScreen


; =============== S U B R O U T I N E =======================================


LBZ2_EndFallingAccel:
		tst.w	(_unkEEA2).w
		beq.s	locK_54AA2
		subi.w	#$100,(_unkEEA2).w
		bra.s	locretK_54AB4
; ---------------------------------------------------------------------------

locK_54AA2:
		cmpi.l	#$FFFE8000,(_unkEE9C).w
		ble.s	locretK_54AB4
		subi.l	#$100,(_unkEE9C).w

locretK_54AB4:
		rts
; End of function LBZ2_EndFallingAccel