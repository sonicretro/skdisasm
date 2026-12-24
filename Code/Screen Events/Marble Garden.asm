; ---------------------------------------------------------------------------

MGZ1_ScreenInit:
		clr.w	(Events_bg+$16).w
		jsr	Reset_TileOffsetPositionActual(pc)
		jmp	Refresh_PlaneFull(pc)
; ---------------------------------------------------------------------------

MGZ1_ScreenEvent:
		move.w	(Screen_shake_offset).w,d0
		add.w	d0,(Camera_Y_pos_copy).w
		jsr	Do_ShakeSound(pc)
		jmp	DrawTilesAsYouMove(pc)
; ---------------------------------------------------------------------------

MGZ1_BackgroundInit:
		jsr_	MGZ1_Deform
		moveq	#0,d0
		moveq	#0,d1
		jsr	Refresh_PlaneFull(pc)
		lea_	MGZ1_BGDeformArray,a4
		lea	(HScroll_table).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------

MGZ1_BackgroundEvent:
		move.w	(Events_routine_bg).w,d0
		jmp	MGZ1_BackgroundEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

MGZ1_BackgroundEvent_Index:
		bra.w	MGZ1BGE_Normal
; ---------------------------------------------------------------------------
		bra.w	MGZ1BGE_Transition
; ---------------------------------------------------------------------------

MGZ1BGE_Normal:
		tst.w	(Events_fg_5).w
		beq.s	locK_511B0
		clr.w	(Events_fg_5).w			; Transition time
		movem.l	d7-a0/a2-a3,-(sp)
		lea	(MGZ2_128x128_Secondary_Kos).l,a1
		lea	(RAM_start+$6B00).l,a2
		jsr	(Queue_Kos).l
		lea	(MGZ2_16x16_Secondary_Kos).l,a1
		lea	(Block_table+$C60).w,a2
		jsr	(Queue_Kos).l
		lea	(MGZ2_8x8_Secondary_KosM).l,a1
		move.w	#tiles_to_bytes($252),d2
		jsr	(Queue_Kos_Module).l		; Queue art, blocks and chunks for act 2
		moveq	#PLCID_14,d0
		jsr	(Load_PLC).l					; Load act 2 PLCs
		movem.l	(sp)+,d7-a0/a2-a3
		addq.w	#4,(Events_routine_bg).w
; loc3_3C8B4:
locK_511B0:
		jsr_	MGZ1_Deform					; Pretty self-explanatory to be honest
		lea_	MGZ1_BGDeformArray,a4
		lea	(HScroll_table).w,a5
		jsr	ApplyDeformation(pc)
		jmp	ShakeScreen_Setup(pc)
; ---------------------------------------------------------------------------

MGZ1BGE_Transition:
		tst.b	(Kos_modules_left).w
		bne.w	locK_51268				; Wait for Kos queue to finish
		move.w	#$201,(Current_zone_and_act).w		; Change act
		clr.b	(Dynamic_resize_routine).w
		clr.b	(Object_load_routine).w
		clr.b	(Rings_manager_routine).w
		clr.b	(Boss_flag).w
		clr.b	(Respawn_table_keep).w			; Reset various managers
		jsr	Clear_Switches(pc)
		movem.l	d7-a0/a2-a3,-(sp)
		jsr	(Load_Level).l
		jsr	(LoadSolids).l
		moveq	#PalID_MGZ2,d0
		jsr	(LoadPalette_Immediate).l
		movem.l	(sp)+,d7-a0/a2-a3
		move.w	#$2E00,d0
		move.w	#$600,d1
		sub.w	d0,(Player_1+x_pos).w
		sub.w	d1,(Player_1+y_pos).w
		sub.w	d0,(Player_2+x_pos).w
		sub.w	d1,(Player_2+y_pos).w
		jsr	Offset_ObjectsDuringTransition(pc)
		sub.w	d0,(Camera_X_pos).w
		sub.w	d1,(Camera_Y_pos).w
		sub.w	d0,(Camera_X_pos_copy).w
		sub.w	d1,(Camera_Y_pos_copy).w
		sub.w	d0,(Camera_min_X_pos).w
		sub.w	d0,(Camera_max_X_pos).w
		sub.w	d1,(Camera_min_Y_pos).w
		sub.w	d1,(Camera_max_Y_pos).w
		move.w	(Camera_max_Y_pos).w,(Camera_target_max_Y_pos).w
		jsr	Reset_TileOffsetPositionActual(pc)
		clr.l	(Events_bg+$10).w
		clr.w	(Events_bg+$14).w
		clr.w	(_unkEEA2).w
	if ~~Sonic3_Alone
		clr.w	(Events_fg_0).w
		clr.w	(Events_fg_2).w
	endif
		clr.w	(Events_routine_bg).w		; Clear flags/values used for BG stuff in act 2
; loc3_3C960:
locK_51268:
		jsr_	MGZ1_Deform
		lea_	MGZ1_BGDeformArray,a4
		lea	(HScroll_table).w,a5
		jmp	ApplyDeformation(pc)

; =============== S U B R O U T I N E =======================================

	if Sonic3_Alone
MGZ1_Deform:
		move.w	(Screen_shake_offset).w,(Camera_Y_pos_BG_copy).w
		move.w	(Camera_X_pos_copy).w,d0
		swap	d0
		clr.w	d0
		asr.l	#2,d0
		move.l	d0,d1
		asr.l	#4,d1
		lea	(HScroll_table+$01C).w,a1
		moveq	#9-1,d2

loc3_3C98A:
		swap	d0
		move.w	d0,-(a1)
		swap	d0
		sub.l	d1,d0
		dbf	d2,loc3_3C98A
		lea	(HScroll_table).w,a1
		move.l	(HScroll_table+$01C).w,d2
		addi.l	#$500,(HScroll_table+$01C).w
		asr.l	#1,d0
		moveq	#5-1,d3

loc3_3C9AA:
		add.l	d2,d0
		addi.l	#$500,d2
		swap	d0
		move.w	d0,(a1)+
		swap	d0
		add.l	d1,d0
		dbf	d3,loc3_3C9AA
		move.w	-2(a1),d0
		move.w	-4(a1),-2(a1)
		move.w	d0,-4(a1)
		rts
; End of function MGZ1_Deform
	endif

; =============== S U B R O U T I N E =======================================


Do_ShakeSound:
		cmpi.b	#6,(Player_1+routine).w
		bhs.s	.return			; If dying, skip this
		tst.w	(Events_bg+$16).w
		bne.s	.return			; If flag is set, skip this
		tst.w	(Screen_shake_flag).w
		bpl.s	.return			; If screen is not shaking continuously, skip this
		move.w	(Level_frame_counter).w,d0
		subq.w	#1,d0
		andi.w	#$F,d0
		bne.s	.return
		moveq	#signextendB(sfx_Rumble2),d0
		jsr	(Play_SFX).l

.return:
		rts
; End of function Do_ShakeSound

; ---------------------------------------------------------------------------
	if Sonic3_Alone
MGZ1_BGDeformArray:
		dc.w    $10,     4,     4,     8,     8,     8,    $D,   $13,     8,     8,     8,     8,   $18, $7FFF
	endif
; ---------------------------------------------------------------------------

MGZ2_ScreenInit:
		clr.l	(Events_bg+$10).w
		clr.l	(Events_bg+$14).w
	if ~~Sonic3_Alone
		clr.w	(Events_fg_0).w
		clr.w	(Events_fg_2).w
	endif
		jsr	Reset_TileOffsetPositionActual(pc)
		jmp	Refresh_PlaneFull(pc)
; ---------------------------------------------------------------------------

MGZ2_ScreenEvent:
		move.w	(Screen_shake_offset).w,d0
		add.w	d0,(Camera_Y_pos_copy).w
	if ~~Sonic3_Alone
		tst.w	(Events_fg_0).w
		beq.s	locK_512D0
		st	(Screen_shake_flag).w		; Turn continuous shaking on

locK_512D0:
	endif
		jsr	Do_ShakeSound(pc)
		move.w	(Events_routine_fg).w,d0
		jmp	MGZ2_ScreenEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

MGZ2_ScreenEvent_Index:
		bra.w	MGZ2SE_Normal
; ---------------------------------------------------------------------------
		bra.w	MGZ2SE_Collapse
; ---------------------------------------------------------------------------
		bra.w	MGZ2SE_MoveBG
; ---------------------------------------------------------------------------

MGZ2SE_Normal:
		tst.w	(Events_fg_4).w
		bne.s	locK_512FA
		jsr	MGZ2_QuakeEvent(pc)
		jsr	MGZ2_ChunkEvent(pc)
		jmp	DrawTilesAsYouMove(pc)
; ---------------------------------------------------------------------------
; loc3_3CA56:
locK_512FA:
		clr.w	(Events_fg_4).w		; Clear background event
		st	(Events_bg+$16).w
		move.w	#$14,(Screen_shake_flag).w
		addq.w	#4,(Events_routine_fg).w

MGZ2SE_Collapse:
		jsr	MGZ2_LevelCollapse(pc)
		tst.w	(Screen_shake_flag).w
		bmi.s	locK_5131A
		jmp	DrawTilesAsYouMove(pc)
; ---------------------------------------------------------------------------
; loc3_3CA76:
locK_5131A:
		lea_	MGZ2_FGVScrollArray,a4
		lea	(HScroll_table+$100).w,a5
		moveq	#$F,d6
		moveq	#$A,d5
		jmp	DrawTilesVDeform(pc)
; ---------------------------------------------------------------------------

MGZ2SE_MoveBG:
		move.l	(Events_bg+$08).w,d0
		cmpi.l	#$50000,d0
		bhs.s	locK_51342
		addi.l	#$800,d0
		move.l	d0,(Events_bg+$08).w
; loc3_3CA9C:
locK_51342:
		swap	d0
		add.w	d0,(Events_bg+$0C).w	; Apply a movement offset for the BG scrolling during the boss
		jmp	DrawTilesAsYouMove(pc)

; =============== S U B R O U T I N E =======================================


MGZ2_LevelCollapse:
		cmpi.b	#6,(Player_1+routine).w
		bhs.w	locretK_514A8		; If dying, don't do anything else
		tst.w	(Screen_shake_flag).w
		bmi.w	locK_5140C			; If shaking continuously, branch
		bne.w	locretK_514A8
		movea.w	$38(a3),a1			; Get chunk line at $700 Y
		lea	$79(a1),a1			; Get chunk at $3C80
		move.w	-8(a3),d0			; Get FG level X chunksize
		subq.w	#3,d0
		moveq	#3-1,d1
; loc3_3CACC:
locK_51372:
		clr.b	(a1)+
		clr.b	(a1)+
		clr.b	(a1)+				; Clear the three main chunks on three lines that comprise the boss battle
		adda.w	d0,a1
		dbf	d1,locK_51372
		lea	(HScroll_table+$102).w,a1
		lea	(HScroll_table+$13C).w,a5
		lea	$28(a5),a6
		move.w	(Camera_Y_pos_copy).w,d0	; Get BG Y camera
		and.w	(Camera_Y_pos_mask).w,d0	; AND it to get tile position
		moveq	#$A-1,d1
; loc3_3CAEE:
locK_51394:
		move.w	d0,(a1)
		addq.w	#4,a1
		clr.l	(a5)+
		clr.l	(a6)+				; Clear scroll values, etc.
		dbf	d1,locK_51394
		jsr	(AllocateObject).l
		bne.s	locK_513FA
		move.w	#$3C90,d1
		move.l	#$5C00790,d2
		move.l	#HScroll_table+$13C,d3
		moveq	#$A-1,d4
; loc3_3CB14:
locK_513BA:
		move.l	#Obj_MGZ2LevelCollapseSolid,(a1)		; Create solid objects that Sonic can stand on as the level collapses
		move.w	d1,x_pos(a1)
		move.w	d2,$2E(a1)
		move.l	d3,$30(a1)
		swap	d2
		jsr	(CreateNewSprite4).l
		bne.s	locK_513FA
		move.l	#Obj_MGZ2LevelCollapseSolid,(a1)
		move.w	d1,x_pos(a1)
		move.w	d2,$2E(a1)
		move.l	d3,$30(a1)
		addi.w	#$20,d1
		swap	d2
		addq.l	#4,d3
		jsr	(CreateNewSprite4).l
		dbne	d4,locK_513BA
; loc3_3CB54:
locK_513FA:
		st	(Screen_shake_flag).w		; Turn quake on
		clr.w	(Events_bg+$06).w
		st	(_unkEEA2).w			; Turn on special VScroll VInt function
		move.w	#4,(Special_V_int_routine).w
; loc3_3CB66:
locK_5140C:
		lea	(HScroll_table+$100).w,a1
		lea	$28(a1),a4
		lea	$14(a4),a5
		lea_	MGZ2_CollapseScrollDelay,a6
		move.w	(Events_bg+$06).w,d0
		addq.w	#1,(Events_bg+$06).w
		moveq	#$A,d1
		moveq	#$A-1,d2
; loc3_3CB82:
locK_5142A:
		cmp.w	(a6)+,d0		; Get scroll delay for each block
		blo.s	locK_51436
		addi.l	#$500,$64(a1)		; Add $500 to Vscroll velocity for this block when not delayed
; loc3_3CB8E:
locK_51436:
		move.l	$64(a1),d3
		add.l	d3,(a5)+		; Add velocity to actual VScroll
		move.w	-4(a5),d3
		cmpi.w	#$2E0,d3
		blo.s	locK_5144C
		move.w	#$2E0,d3		; $2E0 is the maximum scroll
		subq.w	#1,d1			; When maximum scroll is reached, lower amount of "active" scrolling lines
; loc3_3CBA4:
locK_5144C:
		move.w	(Camera_Y_pos_copy).w,d4	; Get BG Y
		sub.w	d3,d4
		move.w	d4,(a4)+
		move.w	d4,(a1)				; Subtract from scroll to get... something
		addq.w	#4,a1
		dbf	d2,locK_5142A			; Repeat until all scrolling parts are off-screen
		move.w	(Level_frame_counter).w,d0
		subq.w	#1,d0
		andi.w	#$F,d0
		bne.s	locK_51470
		moveq	#signextendB(sfx_BigRumble),d0	; Play collapsing sound every 16 frames
		jsr	(Play_SFX).l
; loc3_3CBC8:
locK_51470:
		tst.w	d1
		bne.s	locretK_514A8			; If scrolling chunks still remain, do nothing
		movea.w	$2C(a3),a1			; Get chunk line at $580 Y
		lea	$79(a1),a1			; Get chunk at $3C80 X
		move.w	-8(a3),d0
		subq.w	#3,d0
		moveq	#2,d1
; loc3_3CBDC:
locK_51484:
		clr.b	(a1)+
		clr.b	(a1)+
		clr.b	(a1)+
		adda.w	d0,a1
		dbf	d1,locK_51484
		clr.w	(Screen_shake_flag).w		; Stop quaking
		clr.l	(Events_bg+$08).w		; Stop special tile drawing
		move.w	(Camera_X_pos_copy).w,(Events_bg+$0C).w
		move.w	#$C,(Special_V_int_routine).w	; Set VScroll VInt routine
		addq.w	#4,(Events_routine_fg).w	; Next screen routine
; locret3_3CC00:
locretK_514A8:
		rts
; End of function MGZ2_LevelCollapse


; =============== S U B R O U T I N E =======================================


MGZ2_QuakeEvent:
	if ~~Sonic3_Alone
		tst.w	(Events_fg_2).w
		beq.s	locK_514D8
		bpl.s	locK_514BE
		tst.l	(Nem_decomp_queue).w
		bne.s	locK_514D8
		move.w	#$FF,(Events_fg_2).w

locK_514BE:
		move.w	(Camera_min_Y_pos).w,d0
		beq.s	locK_514D8
		cmpi.w	#$1E0,d0
		beq.s	locK_514D8
		subq.w	#2,d0
		bcc.s	locK_514D4
		moveq	#0,d0
		move.w	d0,(Events_fg_2).w

locK_514D4:
		move.w	d0,(Camera_min_Y_pos).w

locK_514D8:
	endif
		move.w	(Player_1+x_pos).w,d0
		move.w	(Player_1+y_pos).w,d1
		move.w	(Events_bg+$10).w,d2
		jmp	MGZ2_QuakeEvent_Index(pc,d2.w)
; End of function MGZ2_QuakeEvent

; ---------------------------------------------------------------------------

MGZ2_QuakeEvent_Index:
		bra.w	MGZ2_QuakeEventCheck
; ---------------------------------------------------------------------------
		bra.w	MGZ2_QuakeEvent1
; ---------------------------------------------------------------------------
		bra.w	MGZ2_QuakeEvent2
; ---------------------------------------------------------------------------
		bra.w	MGZ2_QuakeEvent3
; ---------------------------------------------------------------------------
		bra.w	MGZ2_QuakeEvent1Cont
; ---------------------------------------------------------------------------
		bra.w	MGZ2_QuakeEvent2Cont
; ---------------------------------------------------------------------------
		bra.w	MGZ2_QuakeEvent3Cont
; ---------------------------------------------------------------------------

MGZ2_QuakeEventCheck:
		lea	(Events_bg+$12).w,a5		; EEE4-EEE6 are flags to determine whether earthquake event has already completed. There are three
		lea_	MGZ2_QuakeEventArray,a1
		moveq	#4,d2
		moveq	#2,d3
; loc3_3CC3A:
locK_51512:
		tst.b	(a5)
		bne.s	locK_51552
		cmp.w	(a1),d0
		blo.s	locK_51552
		cmp.w	2(a1),d0
		bhs.s	locK_51552
		cmp.w	4(a1),d1
		blo.s	locK_51552
		cmp.w	6(a1),d1
		bhs.s	locK_51552
		move.w	d2,(Events_bg+$10).w
		move.w	8(a1),d0
		move.w	d0,(Camera_max_Y_pos).w
		move.w	d0,(Camera_target_max_Y_pos).w
		move.w	$A(a1),d0
		cmpi.w	#4,d2
		bne.s	locK_5154C
		move.w	d0,(Camera_max_X_pos).w	; First earthquake event near start of level makes you go right
	if Sonic3_Alone
		move.w	d0,(Camera_target_max_X_pos).w
	endif
		rts
; ---------------------------------------------------------------------------
; loc3_3CC78:
locK_5154C:
		move.w	d0,(Camera_min_X_pos).w	; The other two make you go left
	if Sonic3_Alone
		move.w	d0,(Camera_target_min_X_pos).w
	endif
		rts
; ---------------------------------------------------------------------------
; loc3_3CC82:
locK_51552:
		lea	$C(a1),a1
		addq.w	#1,a5
		addq.w	#4,d2
		dbf	d3,locK_51512
		rts
; ---------------------------------------------------------------------------

MGZ2_QuakeEvent1:
		cmpi.w	#$780,d0
		blo.w	locK_51656		; If player retreats, revert to normal camera movement
		move.w	(Camera_max_X_pos).w,d0
		cmp.w	(Camera_X_pos).w,d0
		bhi.s	locretK_515A2		; If camera X hasn't reached level X end, branch
		move.w	d0,(Camera_min_X_pos).w	; Lock the screen
	if Sonic3_Alone
		move.w	d0,(Camera_target_min_X_pos).w
	endif
		st	(Events_bg+$12).w			; Set the earthquake flag for this first one
		addi.w	#$C,(Events_bg+$10).w	; Set next quake event routine
	if Sonic3_Alone
		st	(Screen_shake_flag).w
	endif
		jsr	(AllocateObject).l
		bne.s	locretK_515A2
		move.l	#Obj_MGZ2DrillingRobotnik,(a1)
		move.w	#$8E0,x_pos(a1)
		move.w	#$690,y_pos(a1)		; Create drilling Eggman boss sprite
	if ~~Sonic3_Alone
		st	(Screen_shake_flag).w
		st	(Events_fg_0).w			; Start shaking the screen
	endif
; locret3_3CCD2:
locretK_515A2:
		rts
; ---------------------------------------------------------------------------

MGZ2_QuakeEvent2:
		cmpi.w	#$3200,d0
	if Sonic3_Alone
		bhs.w	locK_51656
	else
		blo.s	locK_515B4
		move.w	#$1DF,(Camera_min_Y_pos).w	; If player retreats, reset level height
		bra.w	locK_51656
; ---------------------------------------------------------------------------

locK_515B4:
		move.w	(Camera_max_Y_pos).w,d1
		cmp.w	(Camera_Y_pos).w,d1
		bne.s	locK_515CC
		cmp.w	(Camera_min_Y_pos).w,d1
		beq.s	locK_515CC
		move.w	d1,(Camera_min_Y_pos).w	; Adjust level height during this event
		st	(Events_fg_2+1).w

locK_515CC:
	endif
		move.w	(Camera_min_X_pos).w,d0	; If camera X hasn't reached level X start, branch
		cmp.w	(Camera_X_pos).w,d0
		blo.s	locretK_5160C
		move.w	d0,(Camera_max_X_pos).w	; Lock the screen
	if Sonic3_Alone
		move.w	d0,(Camera_target_max_X_pos).w
	endif
		st	(Events_bg+$13).w			; Set this earthquake flag
		addi.w	#$C,(Events_bg+$10).w	; Set next quake event routine
	if Sonic3_Alone
		st	(Screen_shake_flag).w
	endif
		jsr	(AllocateObject).l
		bne.s	locretK_5160C
		move.l	#Obj_MGZ2DrillingRobotnik,(a1)
		bset	#0,render_flags(a1)
		move.w	#$2FA0,x_pos(a1)
		move.w	#$2D0,y_pos(a1)		; Set Robotnik drilling object
	if ~~Sonic3_Alone
		st	(Screen_shake_flag).w
		st	(Events_fg_0).w			; Start quaking
	endif
; locret3_3CD1C:
locretK_5160C:
		rts
; ---------------------------------------------------------------------------

MGZ2_QuakeEvent3:
		cmpi.w	#$3480,d0			; Same as above, you know the drill (haha, drill...)
		bhs.s	locK_51656
		move.w	(Camera_min_X_pos).w,d0
		cmp.w	(Camera_X_pos).w,d0
		blo.s	locretK_51654
		move.w	d0,(Camera_max_X_pos).w
	if Sonic3_Alone
		move.w	d0,(Camera_target_max_X_pos).w
	endif
		st	(Events_bg+$14).w
		addi.w	#$C,(Events_bg+$10).w
	if Sonic3_Alone
		st	(Screen_shake_flag).w
	endif
		jsr	(AllocateObject).l
		bne.s	locretK_51654
		move.l	#Obj_MGZ2DrillingRobotnik,(a1)
		bset	#0,render_flags(a1)
		move.w	#$3300,x_pos(a1)
		move.w	#$790,y_pos(a1)
	if ~~Sonic3_Alone
		st	(Screen_shake_flag).w
		st	(Events_fg_0).w
	endif
; locret3_3CD64:
locretK_51654:
		rts
; ---------------------------------------------------------------------------
; loc3_3CD66:
locK_51656:
		move.w	#$1000,d0
		move.w	d0,(Camera_max_Y_pos).w
		move.w	d0,(Camera_target_max_Y_pos).w
		move.l	#$6000,d0
		move.l	d0,(Camera_min_X_pos).w
	if Sonic3_Alone
		move.l	d0,(Camera_target_min_X_pos).w
	endif
		clr.w	(Events_bg+$10).w
		rts
; ---------------------------------------------------------------------------

MGZ2_QuakeEvent1Cont:
		cmpi.w	#$980,(Player_1+x_pos).w
		bhs.s	locK_516A2			; Reset level Y end when Sonic has travelled past $980 X
		rts
; ---------------------------------------------------------------------------

MGZ2_QuakeEvent2Cont:
		cmpi.w	#$100,(Player_1+y_pos).w
		bhs.s	locretK_51696
		cmpi.w	#$2F80,(Player_1+x_pos).w
		blo.s	locretK_51696
		move.w	#$6000,d0
		move.w	d0,(Camera_max_X_pos).w
	if Sonic3_Alone
		move.w	d0,(Camera_target_max_X_pos).w
	endif
		bra.s	locK_516A2
; ---------------------------------------------------------------------------
; locret3_3CDAE:
locretK_51696:
		rts
; ---------------------------------------------------------------------------

MGZ2_QuakeEvent3Cont:
		cmpi.w	#$3200,(Player_1+x_pos).w
		blo.s	locK_516A2
		rts
; ---------------------------------------------------------------------------
; loc3_3CDBA:
locK_516A2:
		move.w	#$1000,d0
		move.w	d0,(Camera_max_Y_pos).w
		move.w	d0,(Camera_target_max_Y_pos).w
		clr.w	(Events_bg+$10).w
		rts

; =============== S U B R O U T I N E =======================================


MGZ2_ChunkEvent:
		move.w	(Events_bg+$04).w,d0
		jmp	MGZ2_ChunkEvent_Index(pc,d0.w)
; End of function MGZ2_ChunkEvent

; ---------------------------------------------------------------------------

MGZ2_ChunkEvent_Index:
		bra.w	MGZ2_ChunkEventCheck
; ---------------------------------------------------------------------------
		bra.w	MGZ2_ChunkEvent1
; ---------------------------------------------------------------------------
		bra.w	MGZ2_ChunkEvent2_3
; ---------------------------------------------------------------------------
		bra.w	MGZ2_ChunkEvent2_3
; ---------------------------------------------------------------------------
		bra.w	MGZ2_ChunkEventReset
; ---------------------------------------------------------------------------
		rts
; ---------------------------------------------------------------------------

MGZ2_ChunkEventCheck:
		move.w	(Player_1+x_pos).w,d0
		move.w	(Player_1+y_pos).w,d1
		lea_	MGZ2_ChunkEventArray,a1
		moveq	#4,d2
		moveq	#3-1,d3
; loc3_3CDFA:
locK_516E4:
		cmp.w	(a1),d0
		blo.s	locK_51706
		cmp.w	2(a1),d0
		bhs.s	locK_51706
		cmp.w	4(a1),d1
		blo.s	locK_51706
		cmp.w	6(a1),d1
		bhs.s	locK_51706
		cmpi.w	#4,d2
		bne.s	locK_51712
		tst.w	(Screen_shake_flag).w
		bmi.s	locK_51712		; Only perform the first layout shift event if screen is continually shaking
; loc3_3CE1C:
locK_51706:
		lea	$C(a1),a1
		addq.w	#4,d2
		dbf	d3,locK_516E4
		rts
; ---------------------------------------------------------------------------
; loc3_3CE28:
locK_51712:
		move.w	d2,(Events_bg+$04).w
		clr.w	(Events_bg+$06).w
		clr.w	(Events_bg+$08).w
		move.w	8(a1),(Events_bg+$0A).w
		move.w	$A(a1),(Events_bg+$0C).w

MGZ2_ChunkEvent1:
		move.w	(Events_bg+$06).w,d0
		cmpi.w	#$5C,d0
		blo.s	locK_51762
		clr.w	(Screen_shake_flag).w		; Stop shaking when first chunk event is finished
	if ~~Sonic3_Alone
		clr.w	(Events_fg_0).w		; Reset quake event
	endif
		clr.w	(Camera_min_X_pos).w		; Reset level height
	if Sonic3_Alone
		clr.w	(Camera_target_min_X_pos).w
	endif
		move.w	#$10,(Events_bg+$04).w
		rts
; ---------------------------------------------------------------------------

MGZ2_ChunkEvent2_3:
		move.w	(Events_bg+$06).w,d0
		cmpi.w	#$5C,d0
		blo.s	locK_51762
		move.w	#$6000,d0
		move.w	d0,(Camera_max_X_pos).w	; Reset level end X
	if Sonic3_Alone
		move.w	d0,(Camera_target_max_X_pos).w
	endif
		move.w	#$14,(Events_bg+$04).w
		rts
; ---------------------------------------------------------------------------
; loc3_3CE7C:
locK_51762:
		subq.w	#1,(Events_bg+$08).w
		bpl.s	locretK_517C2
		move.w	#7-1,(Events_bg+$08).w	; Perform the layout change once every seven frames
		move.w	d0,d2
		bsr.s	MGZ2_ModifyChunk
		move.w	(Events_bg+$0A).w,d0
		addi.w	#$80,d0
		sub.w	(Camera_X_pos_copy).w,d0
		bcs.s	locretK_517C2
		cmpi.w	#$1C0,d0			; Calculate the X position of the screen redraw
		bhs.s	locretK_517C2
		move.w	(Events_bg+$0C).w,d0
		lea_	MGZ2_ScreenRedrawArray,a1
		add.w	(a1,d2.w),d0		; Calculate the Y position
		move.w	2(a1,d2.w),d2		; And the number of lines to write
; loc3_3CEB0:
locK_51798:
		move.w	(Camera_Y_pos_copy).w,d3
		and.w	(Camera_Y_pos_mask).w,d3
		cmp.w	d3,d0
		blo.s	locK_517BA
		addi.w	#$F0,d3
		cmp.w	d3,d0
		bhs.s	locK_517BA
		move.w	(Events_bg+$0A).w,d1
		moveq	#8,d6				; Always draw 8 tiles
		swap	d2
		jsr	Setup_TileRowDraw(pc)
		swap	d2
; loc3_3CED2:
locK_517BA:
		addi.w	#$10,d0
		dbf	d2,locK_51798
; locret3_3CEDA:
locretK_517C2:
		rts
; ---------------------------------------------------------------------------

MGZ2_ChunkEventReset:
		cmpi.w	#$2A00,(Player_1+x_pos).w	; When Player has travelled far enough, reset the chunk to its original form
		blo.s	locretK_517D4
		clr.w	(Events_bg+$04).w
		moveq	#$5C,d0
		bra.s	MGZ2_ModifyChunk
; ---------------------------------------------------------------------------
; locret3_3CEEC:
locretK_517D4:
		rts

; =============== S U B R O U T I N E =======================================


MGZ2_ModifyChunk:
		lea_	MGZ2_ChunkReplaceArray,a1
		lea	($FF5880).l,a5
		bsr.s	subK_517EA
		lea	($FF7500).l,a5
; End of function MGZ2_ModifyChunk


; =============== S U B R O U T I N E =======================================

; sub3_3CF00:
subK_517EA:
		lea	(MGZ2_QuakeChunks).l,a4
		adda.w	(a1,d0.w),a4
		moveq	#8-1,d1
; loc3_3CF0C:
locK_517F6:
		move.l	(a4)+,(a5)+
		move.l	(a4)+,(a5)+
		move.l	(a4)+,(a5)+
		move.l	(a4)+,(a5)+
		dbf	d1,locK_517F6
		addq.w	#2,d0
		move.w	d0,(Events_bg+$06).w
		rts
; End of function subK_517EA

; ---------------------------------------------------------------------------

Obj_MGZ2LevelCollapseSolid:
		cmpi.w	#8,(Events_routine_fg).w
		bne.s	locK_51818
		jmp	(Delete_Current_Sprite).l		; Delete control object when next screen event is in effect
; ---------------------------------------------------------------------------
; loc3_3CF2E:
locK_51818:
		movea.l	$30(a0),a1		; Get vertical scroll position for this block
		move.w	$2E(a0),d0		; Get vertical position
		add.w	(a1),d0			; Add it to scroll value to get final Y position
		move.w	d0,y_pos(a0)
		move.b	#32/2,width_pixels(a0)	; Set up width
		bset	#7,status(a0)		; Make it invisible
		moveq	#$1B,d1
		moveq	#$40,d2
		moveq	#$40,d3			; Height, etc.
		move.w	x_pos(a0),d4		; Position
		jmp	(SolidObjectFull2).l
; ---------------------------------------------------------------------------
	if Sonic3_Alone
MGZ2_QuakeEventArray:
		dc.w   $780,  $7C0,  $580,  $600,  $5A0,  $7E0  ; Player X boundaries, Player Y boundaries, Level size reset val
		dc.w  $31C0, $3200,  $1C0,  $280,  $1E0, $2F60
		dc.w  $3440, $3480,  $680,  $700,  $6A0, $32C0
MGZ2_ChunkEventArray:
		dc.w   $F68,  $F78,  $500,  $580,  $F00,  $500  ; Player X boundaries, Player Y boundaries, Screen redraw area
		dc.w  $3680, $3700,  $2F0,  $380, $3700,  $280
		dc.w  $3000, $3080,  $770,  $800, $3080,  $700
MGZ2_ScreenRedrawArray:
		dc.w   $40,  4-1
		dc.w   $50,  4-1
		dc.w   $50,  5-1
		dc.w   $60,  5-1
		dc.w   $60,  4-1
		dc.w   $70,  3-1
		dc.w   $70,  4-1
		dc.w   $80,  4-1
		dc.w   $80,  4-1
		dc.w   $80,  5-1
		dc.w   $80,  5-1
		dc.w   $80,  5-1
		dc.w   $80,  6-1
		dc.w   $90,  6-1
		dc.w   $A0,  5-1
		dc.w   $90,  7-1
		dc.w   $80,  7-1
		dc.w   $90,  7-1
		dc.w   $A0,  6-1
		dc.w   $B0,  5-1
		dc.w   $C0,  4-1
		dc.w   $D0,  3-1
		dc.w   $E0,  2-1
MGZ2_ChunkReplaceArray:
		dc.w  $100, $500
		dc.w  $180, $580
		dc.w  $200, $600
		dc.w  $280, $680
		dc.w  $300, $700
		dc.w  $380, $780
		dc.w     0, $800
		dc.w     0, $880
		dc.w     0, $900
		dc.w     0, $980
		dc.w     0, $A00
		dc.w     0, $A80
		dc.w     0, $B00
		dc.w     0, $B80
		dc.w     0, $C00
		dc.w     0, $C80
		dc.w     0, $D00
		dc.w     0, $D80
		dc.w     0, $E00
		dc.w     0, $E80
		dc.w     0, $F00
		dc.w     0, $F80
		dc.w     0,$1000
		dc.w   $80, $480
MGZ2_CollapseScrollDelay:
		dc.w     $A,   $10,     2,     8,    $E,     6,     0,    $C,   $12,     4
MGZ2_FGVScrollArray:
		dc.w  $3CA0,   $20,   $20,   $20,   $20,   $20,   $20,   $20,   $20, $7FFF
	endif
; ---------------------------------------------------------------------------

MGZ2_BackgroundInit:
		jsr	MGZ2_ClearBottomBG(pc)
		move.w	#4,(Events_routine_bg).w	; Use second background event
		clr.w	(_unkEEA2).w		; Clear VScroll routine flag
		move.w	(Player_1+x_pos).w,d0
		move.w	(Player_1+y_pos).w,d1
		cmpi.w	#$500,d1
		bhs.s	locK_5187E
		cmpi.w	#$3800,d0
		blo.s	locK_518CA
		move.w	#4,(Events_bg+$00).w	; If player is <$500 Y and >$3800 X (Knuckles area presumably)
		move.l	#Obj_MGZ2BGMoveKnux,d1
		cmpi.w	#$3A80,d0
		blo.s	locK_518C0
		move.w	#$220,(Events_bg+$02).w
		bra.s	locK_518CA
; ---------------------------------------------------------------------------
; loc3_3D0C0:
locK_5187E:
		cmpi.w	#$800,d1
		blo.s	locK_518A4
		cmpi.w	#$34C0,d0
		blo.s	locK_518CA
		move.w	#8,(Events_bg+$00).w	; If player is >$800 Y and >$34C0 X
		move.l	#Obj_MGZ2BGMoveSonic,d1
		cmpi.w	#$3800,d0
		blo.s	locK_518C0
		move.w	#$1D0,(Events_bg+$02).w
		bra.s	locK_518CA
; ---------------------------------------------------------------------------
; loc3_3D0E6:
locK_518A4:
		cmpi.w	#$3900,d0
		blo.s	locK_518CA
		move.w	#$C,(Events_bg+$00).w	; If player is >$3900X and inbetween $500 and $800 Y
		move.w	#$1D0,(Events_bg+$02).w
		st	(Events_bg+$0E).w			; Turn off cloud movement
		clr.l	(HScroll_table+$038).w
		bra.s	locK_518CA
; ---------------------------------------------------------------------------
; loc3_3D102:
locK_518C0:
		jsr	(AllocateObject).l
		bne.s	locK_518CA
		move.l	d1,(a1)
; loc3_3D10C:
locK_518CA:
		jsr_	MGZ2_BGDeform
		jsr	Reset_TileOffsetPositionEff(pc)
		clr.l	(HScroll_table).w
		move.w	d2,(HScroll_table+$006).w
		lea_	MGZ2_BGDrawArray,a4
		lea	(HScroll_table).w,a5
		jsr	Refresh_PlaneTileDeform(pc)
		lea_	MGZ2_BGDeformArray,a4
		lea	(HScroll_table+$008).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------

MGZ2_BackgroundEvent:
		move.w	(Events_routine_bg).w,d0
		jmp	MGZ2_BackgroundEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

MGZ2_BackgroundEvent_Index:
		bra.w	MGZ2BGE_GoRefresh
; ---------------------------------------------------------------------------
		bra.w	MGZ2BGE_Normal
; ---------------------------------------------------------------------------
		bra.w	MGZ2BGE_Refresh
; ---------------------------------------------------------------------------

MGZ2BGE_GoRefresh:
		jsr	MGZ2_ClearBottomBG(pc)
		clr.l	(HScroll_table).w
		addq.w	#4,(Events_routine_bg).w
		bra.s	locK_51968
; ---------------------------------------------------------------------------

MGZ2BGE_Normal:
		jsr	MGZ2_BGEventTrigger(pc)
		bne.s	locK_51968		; If BG event has triggered, go refresh the BG
		jsr_	MGZ2_BGDeform
; loc3_3D160:
locK_51926:
		lea_	MGZ2_BGDrawArray,a4
		lea	(HScroll_table).w,a5
		moveq	#$20,d6
		moveq	#2,d5
		jsr	Draw_BG(pc)
		lea_	MGZ2_BGDeformArray,a4
		lea	(HScroll_table+$008).w,a5
		jsr	ApplyDeformation(pc)
		lea_	MGZ2_FGVScrollArray,a4
		lea	(HScroll_table+$126).w,a5
		jsr	Apply_FGVScroll(pc)
		jsr	Get_BGActualEffectiveDiff(pc)
	if Sonic3_Alone
		jmp	ShakeScreen_Setup(pc)
	else
		jsr	ShakeScreen_Setup(pc)
		tst.b	(Background_collision_flag).w
		beq.s	locretK_51966
		jmp	Go_CheckPlayerRelease(pc)			; Only do this if BG collision is on
; ---------------------------------------------------------------------------

locretK_51966:
		rts
	endif
; ---------------------------------------------------------------------------
; loc3_3D190:
locK_51968:
		jsr_	MGZ2_BGDeform
		jsr	Reset_TileOffsetPositionEff(pc)
		move.w	d2,(HScroll_table+$006).w
		addi.w	#$E0,d0
		and.w	(Camera_Y_pos_mask).w,d0
		move.w	d0,(Draw_delayed_position).w
		move.w	#$F,(Draw_delayed_rowcount).w
		addq.w	#4,(Events_routine_bg).w
		bra.s	locK_51994
; ---------------------------------------------------------------------------

MGZ2BGE_Refresh:
		jsr_	MGZ2_BGDeform
; loc3_3D1B8:
locK_51994:
		lea_	MGZ2_BGDrawArray,a4
		lea	(HScroll_table-$04).w,a5
		move.w	(Camera_Y_pos_BG_copy).w,d1
		jsr	Draw_PlaneVertBottomUpComplex(pc)
	if Sonic3_Alone
		bpl.s	locK_51926
		subq.w	#4,(Events_routine_bg).w
		bra.s	locK_51926
	else
		bpl.w	locK_51926
		subq.w	#4,(Events_routine_bg).w
		bra.w	locK_51926
	endif

; =============== S U B R O U T I N E =======================================

	if Sonic3_Alone
MGZ2_BGDeform:
		move.w	(Events_bg+$00).w,d0
		jmp	MGZ2_BGDeform_Index(pc,d0.w)
; End of function MGZ2_BGDeform

; ---------------------------------------------------------------------------

MGZ2_BGDeform_Index:
		bra.w	loc3_3D21E	; 0 - Normal
; ---------------------------------------------------------------------------
		bra.w	loc3_3D1F4	; 4 - Knuckles BG move event
; ---------------------------------------------------------------------------
		bra.w	loc3_3D1EA	; 8 - Sonic BG move event
; ---------------------------------------------------------------------------
		move.w	#$500,d1	; C - After BG move event
		bra.s	loc3_3D220
; ---------------------------------------------------------------------------

loc3_3D1EA:
		move.w	#$8F0,d1
		move.w	#$3200,d2
		bra.s	loc3_3D1FC
; ---------------------------------------------------------------------------

loc3_3D1F4:
		move.w	#$1E0,d1
		move.w	#$3580,d2

loc3_3D1FC:
		move.w	(Camera_Y_pos_copy).w,d0
		sub.w	d1,d0
		add.w	(Events_bg+$02).w,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w		; Effective BG Y is offset, but otherwise matched in ratio during the special BG events
		move.w	(Camera_X_pos_copy).w,d0
		sub.w	d2,d0
		move.w	d0,(Camera_X_pos_BG_copy).w
		move.w	d0,(HScroll_table+$004).w
		move.w	d0,(HScroll_table+$036).w
		bra.s	loc3_3D24C
; ---------------------------------------------------------------------------

loc3_3D21E:
		moveq	#0,d1

loc3_3D220:
		move.w	(Camera_Y_pos_copy).w,d0
		move.w	(Screen_shake_offset).w,d2
		sub.w	d2,d0
		sub.w	d1,d0					; Subtract from that and the special offset for MGZ2 events
		swap	d0
		clr.w	d0
		asr.l	#4,d0
		move.l	d0,d1
		add.l	d0,d0
		add.l	d1,d0
		swap	d0
		add.w	d2,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w		; Effective BG Y is normal 3/16ths normal BG Y during normal play
		clr.w	(Camera_X_pos_BG_copy).w
		clr.w	(HScroll_table+$004).w
		clr.w	(HScroll_table+$036).w

loc3_3D24C:
		move.w	(Camera_X_pos_copy).w,d0
		cmpi.w	#8,(Events_routine_fg).w
		bne.s	loc3_3D25C
		move.w	(Events_bg+$0C).w,d0		; If playing on the boss, use the special camera scrolling set by MGZ2's screen event

loc3_3D25C:
		swap	d0
		clr.w	d0
		asr.l	#1,d0
		move.l	d0,d1
		asr.l	#3,d1
		move.l	d1,d2
		asr.l	#2,d2
		lea	(HScroll_table+$036).w,a1
		moveq	#8-1,d3

loc3_3D270:
		swap	d0
		move.w	d0,-(a1)
		swap	d0
		sub.l	d1,d0
		dbf	d3,loc3_3D270
		tst.w	(Events_bg+$0E).w			; If EEE0 is set, don't bother moving the clouds automatically
		bne.s	loc3_3D28A
		addi.l	#$800,(HScroll_table+$038).w

loc3_3D28A:
		move.l	(HScroll_table+$038).w,d1
		lea	(HScroll_table+$008).w,a1
		lea	MGZ2_BGDeformIndex(pc),a5
		move.l	d2,d0
		asr.l	#1,d2
		moveq	#$F-1,d3

loc3_3D29C:
		move.w	(a5)+,d4
		add.l	d1,d0
		swap	d0
		move.w	d0,(a1,d4.w)
		swap	d0
		add.l	d2,d0
		dbf	d3,loc3_3D29C
		lea	MGZ2_BGDeformOffset(pc),a5
		moveq	#$17-1,d0

loc3_3D2B4:
		move.w	(a5)+,d1
		add.w	d1,(a1)+
		dbf	d0,loc3_3D2B4
		rts
	endif

; =============== S U B R O U T I N E =======================================


MGZ2_ClearBottomBG:
		move.w	(a3),d0
		addq.w	#8,d0
		move.w	d0,$74(a3)
		move.w	d0,$78(a3)
		move.w	d0,$7C(a3)
		rts
; End of function MGZ2_ClearBottomBG


; =============== S U B R O U T I N E =======================================


MGZ2_BGEventTrigger:
		tst.w	(_unkEEA2).w
		beq.s	locK_519CC
		rts
; ---------------------------------------------------------------------------
; loc3_3D2D8:
locK_519CC:
		move.w	(Player_1+x_pos).w,d0
		move.w	(Player_1+y_pos).w,d1
		move.w	(Events_bg+$00).w,d2
		jmp	MGZ2_BGEventTrigger_Index(pc,d2.w)
; End of function MGZ2_BGEventTrigger

; ---------------------------------------------------------------------------

MGZ2_BGEventTrigger_Index:
		bra.w	locK_51A6A	; 0 - Normal
; ---------------------------------------------------------------------------
		bra.w	locK_51A3C	; 4 - Knuckles BG Move Event
; ---------------------------------------------------------------------------
		bra.w	locK_51A04	; 8 - Sonic BG Move Event
; ---------------------------------------------------------------------------
		clr.b	(Background_collision_flag).w	; C - After BG Move
		cmpi.w	#$800,d1		; Turn off BG collision
		blo.w	locK_51AB8
		cmpi.w	#$3A40,d0
		blo.w	locK_51AB8		; If Player (Sonic/Tails) is > $800 Y and > $3A40 X, go back to BG event
		move.w	#8,(Events_bg+$00).w
		rts
; ---------------------------------------------------------------------------
; loc3_3D310:
locK_51A04:
		st	(Background_collision_flag).w		; Set BG collision on
		cmpi.w	#$800,d1
		bhs.s	locK_51A22
		cmpi.w	#$3900,d0
		blo.w	locK_51AB8
		st	(Events_bg+$0E).w		; If Player < $800 Y and > $3900 X, turn off cloud movement
		clr.l	(HScroll_table+$038).w
		moveq	#$C,d0			; Go to after BG Event trigger
		bra.s	locK_51A34
; ---------------------------------------------------------------------------
; loc3_3D32E:
locK_51A22:
		cmpi.w	#$900,d1
		bhs.w	locK_51AB8
		cmpi.w	#$34C0,d0
		bhs.w	locK_51AB8		; If player is > $900 Y or > $34C0 X, continue normal deformation
		moveq	#0,d0
; loc3_3D340:
locK_51A34:
		move.w	d0,(Events_bg+$00).w	; Otherwise, return to normal BG collision trigger
		moveq	#-1,d0
		rts
; ---------------------------------------------------------------------------
; loc3_3D348:
locK_51A3C:
		st	(Background_collision_flag).w		; Set BG collision on
		cmpi.w	#$100,d1
		bhs.s	locK_51A50
		cmpi.w	#$3C00,d0
		blo.s	locK_51A50
		clr.b	(Background_collision_flag).w	; If Player < $100 Y and > $3C00 X, turn off BG collision
; loc3_3D35C:
locK_51A50:
		cmpi.w	#$80,d1
		blo.s	locK_51AB8
		cmpi.w	#$180,d1
		bhs.s	locK_51AB8
		cmpi.w	#$3800,d0
		bhs.s	locK_51AB8		; If player is < $80 Y and > $180 Y and  > $3800 X, continue deformation
		clr.w	(Events_bg+$00).w	; Otherwise
		moveq	#-1,d0
		rts
; ---------------------------------------------------------------------------
; loc3_3D376:
locK_51A6A:
		clr.b	(Background_collision_flag).w
		cmpi.w	#$80,d1
		blo.s	locK_51AB8
		cmpi.w	#$180,d1
		bhs.s	locK_51A8A
		cmpi.w	#$3800,d0
		blo.s	locK_51AB8
		moveq	#4,d0			; If between $80 and $180 Y and > $3800 X, use first BG move
		move.l	#Obj_MGZ2BGMoveKnux,d1
		bra.s	locK_51AA4
; ---------------------------------------------------------------------------
; loc3_3D396:
locK_51A8A:
		cmpi.w	#$800,d1
		blo.s	locK_51AB8
		cmpi.w	#$900,d1
		bhs.s	locK_51AB8
		cmpi.w	#$34C0,d0
		blo.s	locK_51AB8
		moveq	#8,d0			; If between $800 and $900 Y and > $34C0 X, use second BG move
		move.l	#Obj_MGZ2BGMoveSonic,d1
; loc3_3D3B0:
locK_51AA4:
		move.w	d0,(Events_bg+$00).w
		clr.w	(Events_bg+$02).w
		jsr	(AllocateObject).l
		bne.s	locretK_51AB6
		move.l	d1,(a1)
; locret3_3D3C2:
locretK_51AB6:
		rts
; ---------------------------------------------------------------------------
; loc3_3D3C4:
locK_51AB8:
		moveq	#0,d0
		rts
; ---------------------------------------------------------------------------

Obj_MGZ2BGMoveKnux:
		moveq	#4,d0
		move.w	#$400,d1
		move.w	#$38A0,d2
		move.w	#$220,d3
		move.w	#$6000,d4
		bra.s	locK_51AE6
; ---------------------------------------------------------------------------

Obj_MGZ2BGMoveSonic:
		moveq	#8,d0
		move.w	#$A80,d1
		move.w	#$36D0,d2
		move.w	#$1D0,d3
		move.w	#$6000,d4
		st	$38(a0)
; loc3_3D3F2:
locK_51AE6:
		cmp.w	(Events_bg+$00).w,d0
		beq.s	locK_51AF2
		jmp	(Delete_Current_Sprite).l
; ---------------------------------------------------------------------------
; loc3_3D3FE:
locK_51AF2:
		cmp.w	(Player_1+y_pos).w,d1
		bhs.s	locretK_51AFE
		cmp.w	(Player_1+x_pos).w,d2
		blo.s	locK_51B00
; locret3_3D40A:
locretK_51AFE:
		rts
; ---------------------------------------------------------------------------
; loc3_3D40C:
locK_51B00:
		move.w	d3,$2E(a0)
		move.w	d4,$32(a0)
		move.w	(Camera_X_pos_copy).w,d0
		move.w	d0,(Camera_min_X_pos).w
	if Sonic3_Alone
		move.w	d0,(Camera_target_min_X_pos).w
	else
		bset	#7,(Disable_wall_grab).w
	endif
		move.l	#locK_51B1C,(a0)
; loc3_3D426:
locK_51B1C:
		move.w	(Events_bg+$02).w,d0
		cmp.w	$2E(a0),d0			; Wait for BG offset to match given value
		blo.s	locK_51B44
		moveq	#signextendB(sfx_Crash),d0				; Play final crashing sound
		jsr	(Play_SFX).l
		move.w	#$E,(Screen_shake_flag).w	; Do final screen shake
	if ~~Sonic3_Alone
		clr.w	(Events_fg_0).w		; Disable constant screen shaking
		bclr	#7,(Disable_wall_grab).w	; Reenable Knuckles wall grab
	endif
		jmp	(Delete_Current_Sprite).l
; ---------------------------------------------------------------------------
; loc3_3D444:
locK_51B44:
		move.w	(Player_1+x_pos).w,d2
		move.w	(Player_1+y_pos).w,d3
		tst.b	$39(a0)
		beq.s	locK_51B58
		move.w	d0,d1
		addq.w	#1,d1
		bra.s	locK_51B84
; ---------------------------------------------------------------------------
; loc3_3D458:
locK_51B58:
		tst.b	$38(a0)
		bne.s	locK_51B6C
		cmpi.w	#$200,d3
		bhs.s	locK_51B76
		cmpi.w	#$3CB0,d2
		blo.s	locK_51B72
		bra.s	locK_51B76
; ---------------------------------------------------------------------------
; loc3_3D46C:
locK_51B6C:
		cmpi.w	#$3D50,d2	; Second background object check
		blo.s	locK_51B76
; loc3_3D472:
locK_51B72:
		st	$39(a0)
; loc3_3D476:
locK_51B76:
		move.l	$34(a0),d1
		add.l	$30(a0),d1
		move.l	d1,$34(a0)
		swap	d1
; loc3_3D484:
locK_51B84:
		move.w	d1,(Events_bg+$02).w	; Move background offset
		sub.w	d0,d1
		sub.w	d1,(Player_1+y_pos).w
		sub.w	d1,(Player_2+y_pos).w
		rts
; ---------------------------------------------------------------------------
	if Sonic3_Alone
MGZ2_BGDrawArray:
		dc.w   $200, $7FFF
MGZ2_BGDeformArray:
		dc.w    $10,   $10,   $10,   $10,   $10,   $18,     8,   $10,     8,     8,   $10,     8
		dc.w      8,     8,     5,   $2B,    $C,     6,     6,     8,     8,   $18,   $D8, $7FFF
MGZ2_BGDeformIndex:
		dc.w    $1C,   $18,   $1A,    $C,     6,   $14,     2,   $10,   $16,   $12,    $A,     0,     8,     4,    $E
MGZ2_BGDeformOffset:
		dc.w     -5,    -8,     9,    $A,     2,   -$C,     3,   $10,    -1,    $D,   -$F,     6
		dc.w    -$B,    -4,    $E,    -8,   $10,     8,     0,    -8,   $10,     8,     0
	endif