; ---------------------------------------------------------------------------

HCZ1_ScreenInit:
		clr.w	(Events_bg+$16).w
		jsr	Reset_TileOffsetPositionActual(pc)
		jmp	Refresh_PlaneFull(pc)
; ---------------------------------------------------------------------------

HCZ1_ScreenEvent:
		jmp	DrawTilesAsYouMove(pc)
; ---------------------------------------------------------------------------

HCZ1_BackgroundInit:
		jsr	HCZ1_Deform(pc)
		jsr	Reset_TileOffsetPositionEff(pc)
		moveq	#0,d1
		jsr	Refresh_PlaneFull(pc)
		moveq	#$60,d0
		cmp.w	(Events_bg+$10).w,d0
		blt.s	locK_50BAC
		neg.w	d0
		cmp.w	(Events_bg+$10).w,d0
		bgt.s	locK_50BB0
; loc3_3C2BA:
locK_50BAC:
		move.w	d0,(Events_bg+$10).w		; Cap dynamic art reloading value at $60 either way
; loc3_3C2BE:
locK_50BB0:
		lea_	HCZ1_BGDeformArray,a4
		lea	(HScroll_table).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------

HCZ1_BackgroundEvent:
		move.w	(Events_routine_bg).w,d0
		jmp	HCZ1_BackgroundEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

HCZ1_BackgroundEvent_Index:
		bra.w	HCZ1BGE_Normal
; ---------------------------------------------------------------------------
		bra.w	HCZ1BGE_DoTransition
; ---------------------------------------------------------------------------

HCZ1BGE_Normal:
		tst.w	(Events_fg_5).w
		beq.s	locK_50C2A
		clr.w	(Events_fg_5).w				; Do transition
		movem.l	d7-a0/a2-a3,-(sp)
		lea	(HCZ2_128x128_Secondary_Kos).l,a1
		lea	(RAM_start+$A00).l,a2
		jsr	(Queue_Kos).l
		lea	(HCZ2_16x16_Secondary_Kos).l,a1
		lea	(Block_table+$558).w,a2
		jsr	(Queue_Kos).l
		lea	(HCZ2_8x8_Secondary_KosM).l,a1	; Load secondary HCZ2 art, blocks, and chunks so as to not compromise current position
		move.w	#tiles_to_bytes($11B),d2
		jsr	(Queue_Kos_Module).l
		moveq	#PLCID_10,d0
		jsr	(Load_PLC).l
		moveq	#PLCID_11,d0
		jsr	(Load_PLC).l					; load HCZ 2 PLCs
		movem.l	(sp)+,d7-a0/a2-a3
		st	(Events_bg+$16).w
		addq.w	#4,(Events_routine_bg).w
; loc3_3C336:
locK_50C2A:
		jsr	HCZ1_Deform(pc)
		lea	(Camera_Y_pos_BG_copy).w,a6
		lea	(Camera_Y_pos_BG_rounded).w,a5
		moveq	#0,d1
		moveq	#$20,d6
		jsr	Draw_TileRow(pc)
		lea_	HCZ1_BGDeformArray,a4
		lea	(HScroll_table).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------

HCZ1BGE_DoTransition:
		tst.b	(Kos_modules_left).w
		bne.w	locK_50CDC			; Don't do anything else until Kos queue has been cleared
		move.w	#$101,(Current_zone_and_act).w	; Change the act
		clr.b	(Dynamic_resize_routine).w		; Reload resize routine counter
		clr.b	(Object_load_routine).w		; Reload sprite manager
		clr.b	(Rings_manager_routine).w		; Reload ring manager
		clr.b	(Boss_flag).w		; Unlock the screen
		clr.b	(Respawn_table_keep).w		; Refresh sprite/ring memory
		jsr	Clear_Switches(pc)
		move.l	#Obj_HCZWaterSplash,(Reserved_object_4+(object_size*2)).w	; Load the splash object
		move.b	#1,(Reserved_object_4+(object_size*2)+subtype).w
		movem.l	d7-a0/a2-a3,-(sp)
		jsr	(Load_Level).l				; Load HCZ2 layout
		jsr	(LoadSolids).l
		jsr	(CheckLevelForWater).l
		move.w	#$6A0,d0
		move.w	d0,(Water_level).w
		move.w	d0,(Mean_water_level).w
		move.w	d0,(Target_water_level).w	; Set the water up
		moveq	#PalID_HCZ2,d0
		jsr	(LoadPalette_Immediate).l	; Load HCZ2 palette
		movem.l	(sp)+,d7-a0/a2-a3
		move.w	#$3600,d0
		moveq	#0,d1
		sub.w	d0,(Player_1+x_pos).w
		sub.w	d0,(Player_2+x_pos).w
		jsr	Offset_ObjectsDuringTransition(pc)
		sub.w	d0,(Camera_X_pos).w
		sub.w	d0,(Camera_X_pos_copy).w
		sub.w	d0,(Camera_min_X_pos).w
		sub.w	d0,(Camera_max_X_pos).w		; Offset objects/camera position by specified amount
		jsr	Reset_TileOffsetPositionActual(pc)
		clr.w	(Events_routine_bg).w
; loc3_3C3E6:
locK_50CDC:
		jsr	HCZ1_Deform(pc)
		lea	(Camera_Y_pos_BG_copy).w,a6
		lea	(Camera_Y_pos_BG_rounded).w,a5
		moveq	#0,d1
		moveq	#$20,d6
		jsr	Draw_TileRow(pc)
		lea_	HCZ1_BGDeformArray,a4
		lea	(HScroll_table).w,a5
		jmp	ApplyDeformation(pc)

; =============== S U B R O U T I N E =======================================


HCZ1_Deform:
		move.w	(Camera_Y_pos_copy).w,d0		; Get the BG camera Y position
		subi.w	#$610,d0				; Get the difference between that and the water line equilibrium point
		move.w	d0,d1
		asr.w	#2,d0
		move.w	d0,d2
		addi.w	#$190,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w		; The effective BG Y is negative when the BG is above the water line, positive when otherwise
		sub.w	d1,d2					; The difference between the effective BG Y and the actual BG Y difference is what's used to calculate how the water line should be drawn
		move.w	d2,(Events_bg+$10).w
		move.w	(Camera_X_pos_copy).w,d0		; Get the camera BG X
		swap	d0
		clr.w	d0
		tst.w	d2
		beq.w	locK_50DDA		; If equilibrium point, branch
		move.l	d0,d1
		move.l	d0,d3			; Set up deformation scroll value
		asr.l	#7,d3
		moveq	#$30-1,d4
		cmpi.w	#-$60,d2
		bgt.s	locK_50D52
		lea	(HScroll_table+$01A).w,a1	; If background is high enough that water line doesn't have to be messed with, just apply the standard formation to it
; loc3_3C442:
locK_50D3A:
		swap	d1
		move.w	d1,(a1)+
		swap	d1
		sub.l	d3,d1
		swap	d1
		move.w	d1,(a1)+
		swap	d1
		sub.l	d3,d1
		dbf	d4,locK_50D3A
		bra.w	locK_50DDA		; Then finish it up
; ---------------------------------------------------------------------------
; loc3_3C45A:
locK_50D52:
		lea	(HScroll_table+$19A).w,a1
; loc3_3C45E:
locK_50D56:
		swap	d1				; If background camera is lower, then apply water line deformation backwards
		move.w	d1,-(a1)
		swap	d1
		sub.l	d3,d1
		swap	d1
		move.w	d1,-(a1)
		swap	d1
		sub.l	d3,d1
		dbf	d4,locK_50D56
		cmpi.w	#$60,d2
		bge.s	locK_50DDA		; If background camera is low enough that water line doesn't need to be messed with, then end it.
		lea	(HScroll_table+$0DA).w,a1	; Otherwise, the fun begins
		lea	(a1),a5
		lea	(HCZ_WaterlineScroll_Data).l,a6
		move.w	d2,d1
		bmi.s	locK_50DAE
		move.w	d1,d3			; If waterline is displayed below water level
		neg.w	d3
		addi.w	#$60,d3
		lsl.w	#5,d3
		adda.w	d3,a6
		add.w	d3,d3
		adda.w	d3,a6			; Set up area of water line scroll data to use based on position
		subq.w	#1,d1
		moveq	#0,d3
		lsr.w	#1,d1
		bcc.s	locK_50DA0
; loc3_3C4A0:
locK_50D98:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),(a1)+
; loc3_3C4A8:
locK_50DA0:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),(a1)+	; Apply scroll data
		dbf	d1,locK_50D98
		bra.s	locK_50DDA
; ---------------------------------------------------------------------------
; loc3_3C4B6:
locK_50DAE:
		move.w	d1,d3			; If waterline is displayed above water level
		addi.w	#$60,d3
		lsl.w	#5,d3
		adda.w	d3,a6
		add.w	d3,d3
		adda.w	d3,a6			; Set up area of water line scroll data to use based on position
		neg.w	d1
		subq.w	#1,d1
		moveq	#0,d3
		lsr.w	#1,d1
		bcc.s	locK_50DCE
; loc3_3C4CE:
locK_50DC6:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),-(a1)
; loc3_3C4D6:
locK_50DCE:
		move.b	(a6)+,d3
		add.w	d3,d3
		move.w	(a5,d3.w),-(a1)	; Apply scroll data
		dbf	d1,locK_50DC6
; loc3_3C4E2:
locK_50DDA:
		move.l	d0,d1			; Get BG X again
		asr.l	#2,d0
		asr.l	#5,d1
		lea	(HScroll_table).w,a1
		swap	d0
		move.w	d0,(a1)
		move.w	d0,$18(a1)
		move.w	d0,d3
		swap	d0
		sub.l	d1,d0
		swap	d0
		move.w	d0,2(a1)
		move.w	d0,$16(a1)
		swap	d0
		sub.l	d1,d0
		swap	d0
		move.w	d0,4(a1)
		move.w	d0,$14(a1)
		swap	d0
		sub.l	d1,d0
		swap	d0
		move.w	d0,6(a1)
		move.w	d0,$12(a1)
		swap	d0
		sub.l	d1,d0
		swap	d0
		move.w	d0,8(a1)
		move.w	d0,$10(a1)
		swap	d0
		sub.l	d1,d0
		swap	d0
		move.w	d0,$A(a1)
		move.w	d0,$E(a1)
		swap	d0
		sub.l	d1,d0
		swap	d0
		move.w	d0,$C(a1)
		move.w	d0,$19A(a1)
		move.w	d0,d4
		tst.w	d2
		bpl.s	locK_50E68
		lea	(HScroll_table+$0DA).w,a1	; Water line above water
		moveq	#$30-1,d0
; loc3_3C556:
locK_50E4E:
		move.w	d4,(a1)+
		move.w	d4,(a1)+
		dbf	d0,locK_50E4E
		moveq	#$60-1,d0
		add.w	d2,d0
		bmi.s	locretK_50E86
		lea	(HScroll_table+$01A).w,a1
; loc3_3C568:
locK_50E60:
		move.w	d3,(a1)+
		dbf	d0,locK_50E60
		bra.s	locretK_50E86
; ---------------------------------------------------------------------------
; loc3_3C570:
locK_50E68:
		lea	(HScroll_table+$01A).w,a1	; Water line below water
		moveq	#$30-1,d0
; loc3_3C576:
locK_50E6E:
		move.w	d3,(a1)+
		move.w	d3,(a1)+
		dbf	d0,locK_50E6E
		moveq	#$60-1,d0
		sub.w	d2,d0
		bmi.s	locretK_50E86
		lea	(HScroll_table+$19A).w,a1
; loc3_3C588:
locK_50E80:
		move.w	d4,-(a1)
		dbf	d0,locK_50E80
; locret3_3C58E:
locretK_50E86:
		rts
; End of function HCZ1_Deform

; ---------------------------------------------------------------------------
	if Sonic3_Alone
HCZ1_BGDeformArray:
		dc.w    $40,     8,     8,     5,     5,     6,   $F0,     6,     5,     5,     8,     8,   $30, $80C0, $7FFF
	endif

; ---------------------------------------------------------------------------

HCZ2_ScreenInit:
		jsr	Reset_TileOffsetPositionActual(pc)
		jmp	Refresh_PlaneFull(pc)
; ---------------------------------------------------------------------------

HCZ2_ScreenEvent:
		move.w	(Screen_shake_offset).w,d0
		add.w	d0,(Camera_Y_pos_copy).w
		jmp	DrawTilesAsYouMove(pc)
; ---------------------------------------------------------------------------

HCZ2_BackgroundInit:
	if Sonic3_Alone
		cmpi.w	#$C00,(Camera_X_pos_copy).w
		bhs.s	locK_50ED0
		cmpi.w	#$500,(Camera_Y_pos_copy).w
		blo.s	locK_50ED0
	else
		cmpi.w	#$C00,(Camera_X_pos).w
		bhs.s	locK_50ED0
		cmpi.w	#$500,(Camera_Y_pos).w
		blo.s	locK_50ED0
	endif
		move.w	#4,(Events_routine_bg).w	; Special deformation occurs when camera X is less than $C00 and
	if ~~Sonic3_Alone
		jsr	(AllocateObject).l		; camera Y is greater than $500
		bne.s	locK_50EC0
		move.l	#Obj_HCZ2Wall,(a1)

locK_50EC0:
	endif
		jsr	HCZ2_WallMove(pc)
		jsr	Reset_TileOffsetPositionEff(pc)
		jsr	Refresh_PlaneFull(pc)
		jmp	PlainDeformation(pc)
; ---------------------------------------------------------------------------
; loc3_3C5E8:
locK_50ED0:
		move.w	#$10,(Events_routine_bg).w			; Normal deformation
		jsr	HCZ2_Deform(pc)
		jsr	Reset_TileOffsetPositionEff(pc)
		moveq	#0,d1
		jsr	Refresh_PlaneFull(pc)
		lea_	HCZ2_BGDeformArray,a4
		lea	(HScroll_table).w,a5
		jmp	ApplyDeformation(pc)
; ---------------------------------------------------------------------------

HCZ2_BackgroundEvent:
		move.w	(Events_routine_bg).w,d0
		jmp	HCZ2_BackgroundEvent_Index(pc,d0.w)
; ---------------------------------------------------------------------------

HCZ2_BackgroundEvent_Index:
		bra.w	HCZ2BGE_WallMoveInit
; ---------------------------------------------------------------------------
		bra.w	HCZ2BGE_WallMove
; ---------------------------------------------------------------------------
		bra.w	HCZ2BGE_NormalTransition
; ---------------------------------------------------------------------------
		bra.w	HCZ2BGE_NormalRefresh
; ---------------------------------------------------------------------------
		bra.w	HCZ2BGE_Normal
; ---------------------------------------------------------------------------

HCZ2BGE_WallMoveInit:
	if ~~Sonic3_Alone
		jsr	(AllocateObject).l
		bne.s	locK_50F1C
		move.l	#Obj_HCZ2Wall,(a1)

locK_50F1C:
	endif
		addq.w	#4,(Events_routine_bg).w

HCZ2BGE_WallMove:
		tst.w	(Events_fg_5).w
		bne.s	locK_50F64
		jsr	HCZ2_WallMove(pc)
		jsr	DrawBGAsYouMove(pc)
		jsr	PlainDeformation(pc)
		jsr	ShakeScreen_Setup(pc)
		jsr	Get_BGActualEffectiveDiff(pc)
		clr.b	(Background_collision_flag).w
		move.w	(Player_1+x_pos).w,d0
		cmpi.w	#$3F0,d0
		blo.s	locretK_50F62
		cmpi.w	#$C10,d0
		bhs.s	locretK_50F62
		move.w	(Player_1+y_pos).w,d0
		cmpi.w	#$600,d0
		blo.s	locretK_50F62
		cmpi.w	#$840,d0
		bhs.s	locretK_50F62
		st	(Background_collision_flag).w			; Only enable BG tile collision if player is within above parameters
; locret3_3C66A:
locretK_50F62:
		rts
; ---------------------------------------------------------------------------
; loc3_3C66C:
locK_50F64:
		clr.w	(Events_fg_5).w
		tst.w	(Screen_shake_flag).w
		bpl.s	locK_50F72
		clr.w	(Screen_shake_flag).w		; Disable screen shaking if still constant
; loc3_3C67A:
locK_50F72:
		clr.b	(Background_collision_flag).w
		move.w	#$F0,(Draw_delayed_position).w
		move.w	#$F,(Draw_delayed_rowcount).w
		addq.w	#4,(Events_routine_bg).w

HCZ2BGE_NormalTransition:
		move.w	#$400,d1
		moveq	#0,d2
		jsr	Draw_PlaneVertSingleBottomUp(pc)
		bpl.w	PlainDeformation
		jsr	HCZ2_Deform(pc)
		jsr	Reset_TileOffsetPositionEff(pc)
		addi.w	#$E0,d0
		and.w	(Camera_Y_pos_mask).w,d0
		move.w	d0,(Draw_delayed_position).w
		move.w	#$F,(Draw_delayed_rowcount).w
		addq.w	#4,(Events_routine_bg).w
		bra.s	locK_50FB8
; ---------------------------------------------------------------------------

HCZ2BGE_NormalRefresh:
		jsr	HCZ2_Deform(pc)
; loc3_3C6C0:
locK_50FB8:
		moveq	#0,d1
		move.w	(Camera_Y_pos_BG_copy).w,d2
		jsr	Draw_PlaneVertBottomUp(pc)
		bpl.s	locK_50FCE
		addq.w	#4,(Events_routine_bg).w
		bra.s	locK_50FCE
; ---------------------------------------------------------------------------

HCZ2BGE_Normal:
		jsr	HCZ2_Deform(pc)
; loc3_3C6D6:
locK_50FCE:
		lea	(Camera_Y_pos_BG_copy).w,a6
		lea	(Camera_Y_pos_BG_rounded).w,a5
		moveq	#0,d1
		moveq	#$20,d6
		jsr	Draw_TileRow(pc)
		lea_	HCZ2_BGDeformArray,a4
		lea	(HScroll_table).w,a5
	if Sonic3_Alone
		jmp	ApplyDeformation(pc)
	else
		jsr	ApplyDeformation(pc)
		jmp	ShakeScreen_Setup(pc)
	endif

; =============== S U B R O U T I N E =======================================


HCZ2_WallMove:
		cmpi.b	#6,(Player_1+routine).w
		bhs.s	locK_51052			; If player is dead, don't bother
		move.l	#$E000,d0
		cmpi.w	#$A88,(Player_1+x_pos).w
		blo.s	locK_5100C
		move.l	#$14000,d0			; Speed up if player has passed the end already
; loc3_3C70E:
locK_5100C:
		move.w	(Events_bg+$00).w,d1
		beq.s	locK_5102E
		cmpi.w	#-$600,d1
		bgt.s	locK_5103A
		tst.w	(Screen_shake_flag).w		; When wall has travelled $600 pixels
		bpl.s	locK_51052
		move.w	#$E,(Screen_shake_flag).w	; Set screen shake to timed
		moveq	#signextendB(sfx_Crash),d0
		jsr	(Play_SFX).l		; Play final crashing sound
		bra.s	locK_51052
; ---------------------------------------------------------------------------
; loc3_3C730:
locK_5102E:
		cmpi.w	#$680,(Player_1+x_pos).w
		blo.s	locK_51052			; If wall hasn't started moving and player hasn't moved far enough, end.
		st	(Screen_shake_flag).w			; Begin constant screen shake movement
; loc3_3C73C:
locK_5103A:
		sub.l	d0,(Events_bg+$00).w	; Subtract speed from BG X offset
		move.w	(Level_frame_counter).w,d0
		subq.w	#1,d0
		andi.w	#$F,d0
		bne.s	locK_51052
		moveq	#signextendB(sfx_Rumble2),d0
		jsr	(Play_SFX).l		; Play the screen shake sound every 16th frame
; loc3_3C754:
locK_51052:
		move.w	(Camera_Y_pos_copy).w,d0	; Get BG camera Y
		subi.w	#$500,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w	; Offset it by $500 and put it in effective BG Y
		move.w	(Camera_X_pos_copy).w,d0
		subi.w	#$200,d0
		add.w	(Events_bg+$00).w,d0
		move.w	d0,(Camera_X_pos_BG_copy).w	; Do the same with the BG Camera X, offsetting it by the wall movement amount
		rts
; End of function HCZ2_WallMove


; =============== S U B R O U T I N E =======================================


HCZ2_Deform:
		move.w	(Camera_Y_pos_copy).w,d0
	if Sonic3_Alone
		asr.w	#2,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w
	else
		move.w	(Screen_shake_offset).w,d1
		sub.w	d1,d0
		asr.w	#2,d0
		add.w	d1,d0
		move.w	d0,(Camera_Y_pos_BG_copy).w
	endif
		move.w	(Camera_X_pos_copy).w,d0
		swap	d0
		clr.w	d0
		asr.l	#1,d0
		move.l	d0,d1
		asr.l	#3,d1
		lea	(HScroll_table).w,a1
		lea_	HCZ2_BGDeformIndex,a5
		moveq	#0,d2
; loc3_3C794:
locK_5109C:
		move.b	(a5)+,d3
		bmi.s	locK_510B4
		ext.w	d3
		swap	d0
; loc3_3C79C:
locK_510A4:
		move.b	(a5)+,d2
		move.w	d0,(a1,d2.w)
		dbf	d3,locK_510A4
		swap	d0
		sub.l	d1,d0
		bra.s	locK_5109C
; ---------------------------------------------------------------------------
; loc3_3C7AC:
locK_510B4:
		move.w	$12(a1),d0
		sub.w	$A(a1),d0
		move.w	d0,(Events_bg+$10).w
		move.w	6(a1),d0
		sub.w	$12(a1),d0
		move.w	d0,(Events_bg+$12).w
		move.w	4(a1),d0
		sub.w	$12(a1),d0
		move.w	d0,(Events_bg+$14).w
		rts
; End of function HCZ2_Deform

; ---------------------------------------------------------------------------
	if Sonic3_Alone
HCZ2_BGDeformArray:
		dc.w      8,     8,   $90,   $10,     8,   $30,   $18,     8,     8,   $A8,   $30,   $18
		dc.w      8,     8,   $A8,   $30,   $18,     8,     8,   $B0,   $10,     8, $7FFF

HCZ2_BGDeformIndex:
		dc.b  4-1,  $A, $14, $1E, $2C
		dc.b  3-1,  $C, $16, $20
		dc.b  6-1,   0,   8,  $E, $18, $22, $2A
		dc.b  4-1,   2, $10, $1A, $24
		dc.b  2-1, $12, $1C
		dc.b  2-1,   6, $28
		dc.b  2-1,   4, $26
		dc.b  $FF
		even
	else
Obj_HCZ2Wall:
		cmpi.w	#4,(Events_routine_bg).w
		beq.s	locK_510E8
		jmp	(Delete_Current_Sprite).l
; ---------------------------------------------------------------------------

locK_510E8:
		move.w	(Events_bg+$00).w,d4
		neg.w	d4
		addi.w	#$5BE,d4
		move.w	d4,x_pos(a0)
		move.w	#$700,y_pos(a0)
		move.b	#128/2,width_pixels(a0)
		bset	#7,status(a0)
		moveq	#$4B,d1
		move.w	#$100,d2
		move.w	#$100,d3
		jmp	(SolidObjectFull2).l
	endif