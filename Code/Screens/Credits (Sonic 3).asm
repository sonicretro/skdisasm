; ---------------------------------------------------------------------------

S3Credits:
	if Sonic3_Alone
		moveq	#signextendB(cmd_Stop),d0
		jsr	(Play_Music).l
		jsr	(Clear_Nem_Queue).l
		jsr	(Pal_FadeToBlack).l
		lea	(VDP_control_port).l,a6
		move.w	#$8004,(a6)
		move.w	#$8230,(a6)
		move.w	#$8407,(a6)
		move.w	#$8700,(a6)
		move.w	#$8B03,(a6)
		move.w	#$8C81,(a6)
		move.w	#$9011,(a6)
		move.w	#$9200,(a6)
		clr.b	(Water_full_screen_flag).w
		clr.w	(Competition_mode).w
		move	#$2700,sr
		move.w	(VDP_reg_1_command).w,d0
		andi.b	#$BF,d0
		move.w	d0,(VDP_control_port).l
		jsr	(Clear_DisplayData).l
	if FixBugs
		clearRAM	Sprite_table,(Sprite_table_end-Sprite_table)
		clearRAM	H_scroll_buffer,(Collision_response_list_end-H_scroll_buffer)
	else
		; Bug: this should be Sprite_table_End-Sprite_table
		clearRAM	Sprite_table,(Sprite_table_end-Sprite_table)+4
		; Bug: this should be Collision_response_list_End-H_scroll_buffer
		clearRAM	H_scroll_buffer,(Collision_response_list_end-H_scroll_buffer)+4
	endif
		clearRAM	Sprite_table_input,(Sprite_table_input_end-Sprite_table_input)
		clearRAM	Player_1,(Kos_decomp_buffer-Player_1)
		clearRAM	RAM_start+$2000,$2000
		clearRAM	_unkFA80,(DMA_queue-_unkFA80)
		clr.w	(DMA_queue).w
		move.l	#DMA_queue,(DMA_queue_slot).w
		clr.w	(Player_mode).w
		clr.b	(Current_act_2P).w
		clr.w	(Results_screen_2P).w
		clr.b	(Level_started_flag).w
		clr.w	(Anim_Counters).w
		clr.w	(_unkFF98).w
		clr.w	(Competition_mode).w
		clr.l	(Camera_X_pos).w
		clr.l	(Camera_Y_pos).w
		clr.l	(V_scroll_value).w
		clr.l	(_unkF61A).w
		jsr	(Init_SpriteTable).l
		move.l	#vdpComm(tiles_to_bytes(ArtTile_S3Fonts_SmallText),VRAM,WRITE),(VDP_control_port).l
		lea	(ArtNem_S38x16Font).l,a0
		jsr	(Nem_Decomp).l
		move.l	#vdpComm(tiles_to_bytes(ArtTile_S3Fonts_BigText),VRAM,WRITE),(VDP_control_port).l
		lea	(ArtNem_S3CreditsText).l,a0
		jsr	(Nem_Decomp).l
		move.l	#vdpComm(tiles_to_bytes(ArtTile_Ending_Sprites),VRAM,WRITE),(VDP_control_port).l
		lea	(ArtNem_EndingGraphics).l,a0
		jsr	(Nem_Decomp).l
		lea	(ArtKosM_AIZIntroEmeralds).l,a1
		move.w	#tiles_to_bytes(ArtTile_Ending_Emeralds),d2
		jsr	(Queue_Kos_Module).l
		lea	S3CreditsText_Main(pc),a1
		move.w	(a1),d0
		adda.w	d0,a1
		bsr.w	sub3_40A4A
		lea	(Pal_Ending).l,a1
		lea	(Target_palette).w,a2
		moveq	#bytesToLcnt($40),d6

loc3_404AC:
		move.l	(a1)+,(a2)+
		dbf	d6,loc3_404AC
		moveq	#signextendB(mus_Credits3),d0
		jsr	(Play_Music).l
		move.w	#3*60,(_unkFA82).w
		move.b	#VInt_ID_18,(V_int_routine).w
		jsr	(Wait_VSync).l
		move.w	(VDP_reg_1_command).w,d0
		ori.b	#$40,d0
		move.w	d0,(VDP_control_port).l
		jsr	(Pal_FadeFromBlack).l

loc3_404E0:
		move.b	#VInt_ID_18,(V_int_routine).w
		jsr	(Process_Kos_Queue).l
		jsr	(Wait_VSync).l
		addq.w	#1,(Level_frame_counter).w
		jsr	(Process_Sprites).l
		jsr	(Render_Sprites).l
		bsr.w	sub3_4051E
		jsr	(Process_Nem_Queue_Init).l
		jsr	(Process_Kos_Module_Queue).l
		cmpi.b	#GameMode_S3Credits,(Game_mode).w
		beq.w	loc3_404E0
		rts

; =============== S U B R O U T I N E =======================================


sub3_4051E:
		move.w	(_unkFA86).w,d0
		move.w	off_4052A(pc,d0.w),d0
		jmp	off_4052A(pc,d0.w)
; End of function sub3_4051E

; ---------------------------------------------------------------------------
off_4052A:
		dc.w loc3_40530-off_4052A
		dc.w loc3_405AE-off_4052A
		dc.w locret3_4069C-off_4052A
; ---------------------------------------------------------------------------

loc3_40530:
		subq.w	#1,(_unkFA82).w
		bmi.s	loc3_40538
		rts
; ---------------------------------------------------------------------------

loc3_40538:
		move.w	#3*60,(_unkFA82).w
		jsr	(Pal_FadeToBlack).l
		clearRAM	RAM_start+$2000,$1000
		move.w	(_unkFA84).w,d0
		addq.w	#2,d0
		move.w	d0,(_unkFA84).w
		lea	S3CreditsText_Main(pc),a1
		move.w	(a1,d0.w),d0
		beq.w	loc3_405FA
		lea	(a1,d0.w),a1
		bsr.w	sub3_40A4A
		move.b	#VInt_ID_18,(V_int_routine).w
		jsr	(Wait_VSync).l
		jmp	(Pal_FadeFromBlack).l
; ---------------------------------------------------------------------------
		; unused
		move.w	#2,(_unkFA86).w
		lea	S3CreditsText_Dummy(pc),a1
		move.w	(a1),d0
		adda.w	d0,a1
		bsr.w	sub3_40A4A
		lea	(Target_palette).w,a1
		lea	(Normal_palette).w,a2
		moveq	#bytesToLcnt($80),d6

loc3_405A2:
		move.l	(a1)+,(a2)+
		dbf	d6,loc3_405A2
		clr.w	(_unkFA84).w
		rts
; ---------------------------------------------------------------------------

loc3_405AE:
		move.w	(V_scroll_value).w,d0
		addq.w	#1,d0
		move.w	d0,(V_scroll_value).w
		andi.w	#$FF,d0
		beq.s	loc3_405C0
		rts
; ---------------------------------------------------------------------------

loc3_405C0:
		move.w	(_unkFA84).w,d0
		addq.w	#2,d0
		move.w	d0,(_unkFA84).w
		lea	(RAM_start+$2000).l,a2
		btst	#1,d0
		bne.s	loc3_405DC
		lea	(RAM_start+$3000).l,a2

loc3_405DC:
		moveq	#0,d2
		move.w	#bytesToLcnt($1000),d3

loc3_405E2:
		move.l	d2,(a2)+
		dbf	d3,loc3_405E2
		lea	S3CreditsText_Dummy(pc),a1
		move.w	(a1,d0.w),d0
		beq.s	loc3_405FA
		lea	(a1,d0.w),a1
		bra.w	sub3_40A4A
; ---------------------------------------------------------------------------

loc3_405FA:
		jsr	(Pal_FadeToBlack).l
		move.w	#4,(_unkFA86).w
		lea	Pal_EndingEyecatchKnuckles(pc),a1
		cmpi.w	#7,(Chaos_emerald_count).w
		bne.s	loc3_40616
		lea	Pal_EndingS3Logo(pc),a1

loc3_40616:
		lea	(Target_palette_line_3).w,a2
		moveq	#bytesToLcnt($40),d0

loc3_4061C:
		move.l	(a1)+,(a2)+
		dbf	d0,loc3_4061C
		clearRAM	RAM_start+$2000,$2000
		bset	#0,(_unkFA88).w
		clr.l	(V_scroll_value).w
		lea	Child6_EndingS3Logo(pc),a1
		cmpi.w	#7,(Chaos_emerald_count).w
		beq.s	loc3_40656
		lea	S3CreditsText_TryAgain(pc),a1
		bsr.w	sub3_40A4A
		lea	Child6_EndingTryAgain(pc),a1

loc3_40656:
		move.w	(a1)+,d0
		lea	(Reserved_object_4+object_size).w,a2

loc3_4065C:
		move.l	(a1)+,(a2)
		lea	next_object(a2),a2
		dbf	d0,loc3_4065C
		jsr	(Process_Sprites).l
		jsr	(Render_Sprites).l
		move.b	#VInt_ID_18,(V_int_routine).w
		jsr	(Wait_VSync).l
		jmp	(Pal_FadeFromBlack).l
; ---------------------------------------------------------------------------
Child6_EndingS3Logo:
		dc.w 3-1
		dc.l loc3_4069E
		dc.l loc3_4078C
		dc.l loc3_407FC
Child6_EndingTryAgain:
		dc.w 2-1
		dc.l loc3_40896
		dc.l loc3_409A2
; ---------------------------------------------------------------------------

locret3_4069C:
		rts
; ---------------------------------------------------------------------------

loc3_4069E:
		move.l	#loc3_406E2,(a0)
		move.w	a0,(_unkFAA4).w
		move.l	#Map_EndingGraphics,mappings(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sprites,2,1),art_tile(a0)
		move.w	#$280,priority(a0)
		move.b	#128/2,width_pixels(a0)
		move.b	#128/2,height_pixels(a0)
		move.b	#0,mapping_frame(a0)
		move.w	#$120,x_pos(a0)
		move.w	#$40,y_pos(a0)
		move.w	#60,$2E(a0)
		rts
; ---------------------------------------------------------------------------

loc3_406E2:
		subq.w	#1,$2E(a0)
		bmi.s	loc3_406EA
		rts
; ---------------------------------------------------------------------------

loc3_406EA:
		move.l	#loc3_406F0,(a0)

loc3_406F0:
		jsr	(MoveSprite).l
		cmpi.w	#$F0,y_pos(a0)
		bcs.s	loc3_40712
		move.w	y_vel(a0),d0
		bmi.s	loc3_40712
		asr.w	#1,d0
		cmpi.w	#$80,d0
		bcs.s	loc3_40718
		neg.w	d0
		move.w	d0,y_vel(a0)

loc3_40712:
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40718:
		move.l	#loc3_40728,(a0)
		move.w	#$F0,y_pos(a0)
		clr.w	$2E(a0)

loc3_40728:
		subq.w	#1,$2E(a0)
		bmi.s	loc3_40734
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40734:
		move.w	#1,$2E(a0)
		move.w	$3A(a0),d0
		cmpi.w	#6,d0
		bcc.s	loc3_40762
		addq.w	#1,$3A(a0)
		lsl.w	#5,d0
		lea	Pal_EndingS3LogoFlash(pc),a1
		adda.w	d0,a1
		lea	(Normal_palette_line_3).w,a2
		moveq	#bytesToLcnt($20),d0

loc3_40756:
		move.l	(a1)+,(a2)+
		dbf	d0,loc3_40756
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40762:
		move.l	#loc3_40774,(a0)
		move.w	#6*60,$2E(a0)
		bset	#5,$38(a0)

loc3_40774:
		subq.w	#1,$2E(a0)
		bmi.s	loc3_40780
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40780:
		move.b	#GameMode_SegaScreen,(Game_mode).w
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_4078C:
		move.l	#loc3_407CC,(a0)
		move.l	#Map_EndingGraphics,mappings(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sprites,3,1),art_tile(a0)
		move.w	#$100,priority(a0)
		move.b	#48/2,width_pixels(a0)
		move.b	#48/2,height_pixels(a0)
		move.b	#1,mapping_frame(a0)
		move.w	#$100,x_pos(a0)
		move.w	#$11C,y_pos(a0)
		move.l	#AniRaw_41932,$30(a0)

loc3_407CC:
		bsr.w	sub3_407DC
		jsr	(Animate_Raw).l
		jmp	(Draw_Sprite).l

; =============== S U B R O U T I N E =======================================


sub3_407DC:
		movea.w	(_unkFAA4).w,a1
		btst	#5,$38(a1)
		beq.s	locret3_407FA
		clr.b	anim_frame_timer(a0)
		clr.b	anim_frame(a0)
		move.l	#AniRaw_41936,$30(a0)
		move.l	(sp),(a0)

locret3_407FA:
		rts
; End of function sub3_407DC

; ---------------------------------------------------------------------------

loc3_407FC:
		move.l	#loc3_40844,(a0)
		move.l	#Map_EndingGraphics,mappings(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sprites,3,1),art_tile(a0)
		move.w	#$100,priority(a0)
		move.b	#24/2,width_pixels(a0)
		move.b	#48/2,height_pixels(a0)
		move.b	#1,mapping_frame(a0)
		bset	#0,render_flags(a0)
		move.w	#$140,x_pos(a0)
		move.w	#$11C,y_pos(a0)
		lea	ChildObjDat_4192A(pc),a2
		jsr	(CreateChild1_Normal).l

loc3_40844:
		lea	AniRaw_41941(pc),a1
		jsr	(Animate_RawNoSST).l
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40854:
		move.l	#loc3_40886,(a0)
		move.l	#Map_EndingGraphics,mappings(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sprites,3,1),art_tile(a0)
		move.w	#$180,priority(a0)
		move.b	#24/2,width_pixels(a0)
		move.b	#24/2,height_pixels(a0)
		move.b	#1,mapping_frame(a0)
		bset	#0,render_flags(a0)

loc3_40886:
		lea	AniRaw_41945(pc),a1
		jsr	(Animate_RawNoSST).l
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40896:
		move.l	#loc3_408D6,(a0)
		move.l	#Map_EndingGraphics,mappings(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sprites,2,1),art_tile(a0)
		move.w	#$100,priority(a0)
		move.b	#32/2,width_pixels(a0)
		move.b	#40/2,height_pixels(a0)
		move.b	#$C,mapping_frame(a0)
		move.w	#$12C,x_pos(a0)
		move.w	#$E8,y_pos(a0)
		move.l	#loc3_408E6,$34(a0)

loc3_408D6:
		lea	AniRaw_41950(pc),a1
		jsr	(Animate_RawNoSSTMultiDelay).l
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_408E6:
		move.l	#loc3_408F0,(a0)
		bra.w	loc3_40A02
; ---------------------------------------------------------------------------

loc3_408F0:
		movea.w	$44(a0),a1
		btst	#7,status(a1)
		beq.s	loc3_4090A
		move.l	#loc3_40910,(a0)
		move.l	#loc3_40920,$34(a0)

loc3_4090A:
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40910:
		lea	AniRaw_41959(pc),a1
		jsr	(Animate_RawNoSSTMultiDelay).l
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40920:
		move.l	#loc3_408D6,(a0)
		move.l	#loc3_408E6,$34(a0)
		rts
; ---------------------------------------------------------------------------

loc3_40930:
		move.l	#loc3_40962,(a0)
		move.l	#Map_AIZIntroEmeralds,mappings(a0)
		move.w	#make_art_tile(ArtTile_Ending_Emeralds,3,1),art_tile(a0)
		move.w	#$80,priority(a0)
		move.b	#8/2,width_pixels(a0)
		move.b	#8/2,height_pixels(a0)
		moveq	#0,d0
		move.b	subtype(a0),d0
		add.w	d0,d0
		move.w	d0,$2E(a0)

loc3_40962:
		subq.w	#1,$2E(a0)
		bpl.s	loc3_40974
		move.l	#loc3_4097A,(a0)
		move.w	#-$300,y_vel(a0)

loc3_40974:
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_4097A:
		jsr	(MoveSprite_LightGravity).l
		tst.w	y_vel(a0)
		bmi.s	loc3_4099C
		movea.w	$46(a0),a1
		move.w	y_pos(a1),d0
		subq.w	#4,d0
		cmp.w	y_pos(a0),d0
		bhi.s	loc3_4099C
		jsr	(Go_Delete_Sprite).l

loc3_4099C:
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_409A2:
		move.l	#loc3_409E0,(a0)
		move.l	#Map_EndingGraphics,mappings(a0)
		move.w	#make_art_tile(ArtTile_Ending_Sprites,2,1),art_tile(a0)
		move.w	#$180,priority(a0)
		move.b	#40/2,width_pixels(a0)
		move.b	#56/2,height_pixels(a0)
		move.b	#$E,mapping_frame(a0)
		move.w	#$118,x_pos(a0)
		move.w	#$E0,y_pos(a0)
		move.w	#6*60,$2E(a0)

loc3_409E0:
		subq.w	#1,$2E(a0)
		bmi.s	loc3_409F6
		lea	AniRaw_4194C(pc),a1
		jsr	(Animate_RawNoSST).l
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_409F6:
		move.b	#GameMode_SegaScreen,(Game_mode).w
		jmp	(Draw_Sprite).l
; ---------------------------------------------------------------------------

loc3_40A02:
		lea	(Collected_emeralds_array).w,a2
		moveq	#0,d1
		moveq	#0,d2
		moveq	#7-1,d3

loc3_40A0C:
		tst.b	(a2)+
		bne.s	loc3_40A42
		jsr	(AllocateObject).l
		bne.s	loc3_40A42
		move.l	#loc3_40930,(a1)
		move.b	d1,mapping_frame(a1)
		move.b	d2,subtype(a1)
		move.w	x_pos(a0),d4
		addi.w	#$C,d4
		move.w	d4,x_pos(a1)
		move.w	y_pos(a0),y_pos(a1)
		move.w	a0,$46(a1)
		addq.b	#2,d2
		move.w	a1,$44(a0)

loc3_40A42:
		addq.b	#1,d1
		dbf	d3,loc3_40A0C
		rts

; =============== S U B R O U T I N E =======================================


sub3_40A4A:
		move.w	(a1)+,d6

loc3_40A4C:
		bsr.w	sub3_40A5C
		dbf	d6,loc3_40A4C
		bset	#0,(_unkFA88).w
		rts
; End of function sub3_40A4A


; =============== S U B R O U T I N E =======================================


sub3_40A5C:
		lea	(RAM_start+$2000).l,a2
		move.w	(a1)+,d0
		adda.w	d0,a2

loc3_40A66:
		moveq	#0,d0
		move.b	(a1)+,d0
		beq.w	loc3_40B10
		move.w	d0,d1
		subi.b	#"a",d0
		bcs.s	loc3_40A9A
		lea	(S3Credits_PlaneMapSmall).l,a3
		lsl.w	#2,d0
		adda.w	d0,a3
		move.w	(a3)+,(a2)+
		move.l	a2,d2
		addi.w	#$7E,d2
		andi.l	#$FFFF3FFF,d2
		ori.l	#$2000,d2
		movea.l	d2,a4
		move.w	(a3)+,(a4)
		bra.s	loc3_40A66
; ---------------------------------------------------------------------------

loc3_40A9A:
		cmpi.b	#" ",d1
		bne.s	loc3_40AA6
		moveq	#$1D,d1
		bra.w	loc3_40ACE
; ---------------------------------------------------------------------------

loc3_40AA6:
		cmpi.b	#".",d1
		bne.s	loc3_40AB2
		moveq	#$1A,d1
		bra.w	loc3_40ACE
; ---------------------------------------------------------------------------

loc3_40AB2:
		cmpi.b	#"(",d1
		bne.s	loc3_40ABE
		moveq	#$1B,d1
		bra.w	loc3_40ACE
; ---------------------------------------------------------------------------

loc3_40ABE:
		cmpi.b	#")",d1
		bne.s	loc3_40ACA
		moveq	#$1C,d1
		bra.w	loc3_40ACE
; ---------------------------------------------------------------------------

loc3_40ACA:
		subi.b	#"A",d1

loc3_40ACE:
		add.w	d1,d1
		lea	(S3Credits_PlaneMapLarge).l,a3
		move.w	(a3,d1.w),d1
		lea	(a3,d1.w),a3
		move.w	(a3)+,d0
		movea.l	a2,a4
		moveq	#2,d3

loc3_40AE4:
		move.w	d0,d1
		movea.l	a4,a5

loc3_40AE8:
		move.w	(a3)+,(a5)+
		dbf	d1,loc3_40AE8
		move.l	a4,d2
		addi.w	#$80,d2
		andi.l	#$FFFF3FFF,d2
		ori.l	#$2000,d2
		movea.l	d2,a4
		dbf	d3,loc3_40AE4
		addq.w	#1,d0
		add.w	d0,d0
		adda.w	d0,a2
		bra.w	loc3_40A66
; ---------------------------------------------------------------------------

loc3_40B10:
		move.l	a1,d0
		btst	#0,d0
		beq.s	locret3_40B1A
		addq.l	#1,a1

locret3_40B1A:
		rts
; End of function sub3_40A5C

; ---------------------------------------------------------------------------
S3CreditsText_TryAgain:
		dc.w 1-1
		dc.w $996
		dc.b "TRY  AGAIN",0
		even
S3CreditsText_Main:
		dc.w word3_40B7C-S3CreditsText_Main
		dc.w word3_40B94-S3CreditsText_Main
		dc.w word3_40BC2-S3CreditsText_Main
		dc.w word3_40BEC-S3CreditsText_Main
		dc.w word3_40C16-S3CreditsText_Main
		dc.w word3_40C42-S3CreditsText_Main
		dc.w word3_40C5E-S3CreditsText_Main
		dc.w word3_40C86-S3CreditsText_Main
		dc.w word3_40CB8-S3CreditsText_Main
		dc.w word3_40CFC-S3CreditsText_Main
		dc.w word3_40D1E-S3CreditsText_Main
		dc.w word3_40D62-S3CreditsText_Main
		dc.w word3_40D90-S3CreditsText_Main
		dc.w word3_40DB6-S3CreditsText_Main
		dc.w word3_40DDA-S3CreditsText_Main
		dc.w word3_40E00-S3CreditsText_Main
		dc.w word3_40E34-S3CreditsText_Main
		dc.w word3_40E68-S3CreditsText_Main
		dc.w word3_40EA4-S3CreditsText_Main
		dc.w word3_40EC6-S3CreditsText_Main
		dc.w word3_40EF8-S3CreditsText_Main
		dc.w word3_40F2A-S3CreditsText_Main
		dc.w word3_40F5E-S3CreditsText_Main
		dc.w word3_40F88-S3CreditsText_Main
		dc.w word3_40FB8-S3CreditsText_Main
		dc.w word3_40FF4-S3CreditsText_Main
		dc.w word3_41028-S3CreditsText_Main
		dc.w word3_4105C-S3CreditsText_Main
		dc.w word3_4108C-S3CreditsText_Main
		dc.w word3_410D8-S3CreditsText_Main
		dc.w word3_41124-S3CreditsText_Main
		dc.w word3_4117C-S3CreditsText_Main
		dc.w word3_411B0-S3CreditsText_Main
		dc.w word3_411F4-S3CreditsText_Main
		dc.w word3_41244-S3CreditsText_Main
		dc.w word3_41290-S3CreditsText_Main
		dc.w word3_412C4-S3CreditsText_Main
		dc.w word3_41314-S3CreditsText_Main
		dc.w word3_4134C-S3CreditsText_Main
		dc.w 0
word3_40B7C:	dc.w 2-1
		dc.w $598
		dc.b "SONIC  III",0
		even
		dc.w $8A2
		dc.b "staff",0
		even
word3_40B94:	dc.w 2-1
		dc.w $48E
		dc.b "    executive producer",0
		even
		dc.w $78A
		dc.b "HAYAO  NAKAYAMA",0
		even
word3_40BC2:	dc.w 2-1
		dc.w $490
		dc.b "    project manager",0
		even
		dc.w $78E
		dc.b "HISASHI  SUZUKI",0
		even
word3_40BEC:	dc.w 2-1
		dc.w $490
		dc.b "    project manager",0
		even
		dc.w $78A
		dc.b "SHINOBU  TOYODA",0
		even
word3_40C16:	dc.w 2-1
		dc.w $490
		dc.b "    project manager",0
		even
		dc.w $78A
		dc.b "MASAHARU  YOSHII",0
		even
word3_40C42:	dc.w 2-1
		dc.w $4A0
		dc.b "producer",0
		even
		dc.w $798
		dc.b "YUJ I  NAKA",0
		even
word3_40C5E:	dc.w 2-1
		dc.w $498
		dc.b "    director",0
		even
		dc.w $786
		dc.b "HIROKAZU  YASUHARA",0
		even
word3_40C86:	dc.w 2-1
		dc.w $48C
		dc.b "     lead game designer",0
		even
		dc.w $786
		dc.b "HIROKAZU  YASUHARA",0
		even
word3_40CB8:	dc.w 3-1
		dc.w $48A
		dc.b "    senior game designers",0
		even
		dc.w $688
		dc.b "HISAYOSHI YOSHIDA",0
		even
		dc.w $990
		dc.b "TAKASHI  IIZUKA",0
		even
word3_40CFC:	dc.w 2-1
		dc.w $498
		dc.b "lead programmer",0
		even
		dc.w $796
		dc.b "YUJ I  NAKA",0
		even
word3_40D1E:	dc.w 3-1
		dc.w $48E
		dc.b "    senior programmers",0
		even
		dc.w $688
		dc.b "HIROSHI NIKAIDOH",0
		even
		dc.w $980
		dc.b "MASANOBU YAMAMOTO",0
		even
word3_40D62:	dc.w 2-1
		dc.w $496
		dc.b "character designer",0
		even
		dc.w $784
		dc.b "TAKASHI THOMAS YUDA",0
		even
word3_40D90:	dc.w 2-1
		dc.w $496
		dc.b "    cg  artist",0
		even
		dc.w $78E
		dc.b "KUNITAKE   AOKI",0
		even
word3_40DB6:	dc.w 2-1
		dc.w $4A0
		dc.b "animator",0
		even
		dc.w $784
		dc.b "TAKASHI THOMAS YUDA",0
		even
word3_40DDA:	dc.w 2-1
		dc.w $49A
		dc.b "enemy artist",0
		even
		dc.w $786
		dc.b "SATOSHI YOKOKAWA",0
		even
word3_40E00:	dc.w 3-1
		dc.w $498
		dc.b "scene artists",0
		even
		dc.w $690
		dc.b "KUNITAKE  AOKI",0
		even
		dc.w $992
		dc.b "CHIE YOSHIDA",0
		even
word3_40E34:	dc.w 3-1
		dc.w $49A
		dc.b "scene artists",0
		even
		dc.w $690
		dc.b "TSUNEKO  AOKI",0
		even
		dc.w $990
		dc.b "SHIGERU  OKADA",0
		even
word3_40E68:	dc.w 3-1
		dc.w $49A
		dc.b "scene artists",0
		even
		dc.w $684
		dc.b "TAKASHI THOMAS YUDA",0
		even
		dc.w $986
		dc.b "SATOSHI YOKOKAWA",0
		even
word3_40EA4:	dc.w 2-1
		dc.w $498
		dc.b "art assistant",0
		even
		dc.w $78E
		dc.b "OSAMU  OHASHI",0
		even
word3_40EC6:	dc.w 3-1
		dc.w $498
		dc.b "music composers",0
		even
		dc.w $694
		dc.b "BRAD  BUXER",0
		even
		dc.w $98E
		dc.b "BOBBY BROOKS",0
		even
word3_40EF8:	dc.w 3-1
		dc.w $498
		dc.b "music composers",0
		even
		dc.w $692
		dc.b "DARRYL  ROSS",0
		even
		dc.w $992
		dc.b "GEOFF GRACE",0
		even
word3_40F2A:	dc.w 3-1
		dc.w $498
		dc.b "music composers",0
		even
		dc.w $68C
		dc.b "DOUG  GRIGSBY III",0
		even
		dc.w $996
		dc.b "SCIROCCO",0
		even
word3_40F5E:	dc.w 3-1
		dc.w $498
		dc.b "sega sound team",0
		even
		dc.w $6A2
		dc.b "BO",0
		even
		dc.w $98E
		dc.b "SACHIO  OGAWA",0
		even
word3_40F88:	dc.w 3-1
		dc.w $498
		dc.b "sega sound team",0
		even
		dc.w $69C
		dc.b "MILPO",0
		even
		dc.w $986
		dc.b "MASARU  SETSUMARU",0
		even
word3_40FB8:	dc.w 3-1
		dc.w $498
		dc.b "sega sound team",0
		even
		dc.w $68A
		dc.b "TATSUYUKI  MAEDA",0
		even
		dc.w $986
		dc.b "TOMONORI  SAWADA",0
		even
word3_40FF4:	dc.w 3-1
		dc.w $498
		dc.b "sega sound team",0
		even
		dc.w $68C
		dc.b "MASAYUKI NAGAO",0
		even
		dc.w $994
		dc.b "J UN SENOUE",0
		even
word3_41028:	dc.w 2-1
		dc.w $490
		dc.b "sound project coordinator",0
		even
		dc.w $78A
		dc.b "    HISAKI  NIMIYA",0
		even
word3_4105C:	dc.w 2-1
		dc.w $490
		dc.b "       marketing      ",0
		even
		dc.w $78A
		dc.b "    PAMELA  KELLY",0
		even
word3_4108C:	dc.w 3-1
		dc.w $490
		dc.b " executive management ",0
		even
		dc.w $680
		dc.b " SHOUICHIROU IRIMAJ IRI",0
		even
		dc.w $98A
		dc.b "  TOM  KAL INSKE  ",0
		even
word3_410D8:	dc.w 3-1
		dc.w $490
		dc.b " executive coordinator",0
		even
		dc.w $680
		dc.b "     MAMORU  SHIGETA    ",0
		even
		dc.w $98A
		dc.b "  TOMIO  TAKAMI  ",0
		even
word3_41124:	dc.w 3-1
		dc.w $490
		dc.b " executive coordinator",0
		even
		dc.w $680
		dc.b "    DIANE  A  FORNASIER   ",0
		even
		dc.w $980
		dc.b "       ROGER  HECTOR      ",0
		even
word3_4117C:	dc.w 2-1
		dc.w $490
		dc.b " executive coordinator",0
		even
		dc.w $780
		dc.b " TAKAHARU  UTSUNOMIYA",0
		even
word3_411B0:	dc.w 3-1
		dc.w $490
		dc.b " sound special thanks ",0
		even
		dc.w $680
		dc.b " MAYUMI NINA SAKAZAKI",0
		even
		dc.w $98A
		dc.b "        (MRM)",0
		even
word3_411F4:	dc.w 3-1
		dc.w $490
		dc.b " sound special thanks ",0
		even
		dc.w $680
		dc.b "         CUBE  CORP.   ",0
		even
		dc.w $980
		dc.b "         OPUS CORP.   ",0
		even
word3_41244:	dc.w 3-1
		dc.w $490
		dc.b " sound special thanks ",0
		even
		dc.w $680
		dc.b "  MASANORI  NAKAYAMA",0
		even
		dc.w $980
		dc.b "       (STUDIO WHO) ",0
		even
word3_41290:	dc.w 2-1
		dc.w $490
		dc.b " sound special thanks ",0
		even
		dc.w $780
		dc.b "     HOWARD  DROSSIN",0
		even
word3_412C4:	dc.w 3-1
		dc.w $490
		dc.b "    special thanks    ",0
		even
		dc.w $680
		dc.b "   DEBORAH MCCRACKEN  ",0
		even
		dc.w $980
		dc.b "       EMI  KAWAMURA  ",0
		even
word3_41314:	dc.w 2-1
		dc.w $490
		dc.b "    special thanks    ",0
		even
		dc.w $780
		dc.b "       J INA  ISHIWATARI",0
		even
word3_4134C:	dc.w 2-1
		dc.w $490
		dc.b "     presented by",0
		even
		dc.w $78A
		dc.b "          SEGA           ",0
		even
S3CreditsText_Dummy:
		dc.w word3_4138C-S3CreditsText_Dummy
		dc.w word3_41396-S3CreditsText_Dummy
		dc.w word3_413A0-S3CreditsText_Dummy
		dc.w word3_413AA-S3CreditsText_Dummy
		dc.w word3_413B4-S3CreditsText_Dummy
		dc.w word3_413BE-S3CreditsText_Dummy
		dc.w 0
word3_4138C:	dc.w 2-1
		dc.w $1310
		dc.b "a",0
		even
		dc.w $1710
		dc.b "A",0
		even
word3_41396:	dc.w 2-1
		dc.w $1310
		dc.b "b",0
		even
		dc.w $1710
		dc.b "B",0
		even
word3_413A0:	dc.w 2-1
		dc.w $1310
		dc.b "c",0
		even
		dc.w $1710
		dc.b "C",0
		even
word3_413AA:	dc.w 2-1
		dc.w $310
		dc.b "d",0
		even
		dc.w $710
		dc.b "D",0
		even
word3_413B4:	dc.w 2-1
		dc.w $1310
		dc.b "e",0
		even
		dc.w $1710
		dc.b "E",0
		even
word3_413BE:	dc.w 2-1
		dc.w $310
		dc.b "f",0
		even
		dc.w $710
		dc.b "F",0
		even
S3Credits_PlaneMapSmall:
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText,0,0),     make_art_tile(ArtTile_S3Fonts_SmallText+1,0,0)	; a
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+2,0,0),   make_art_tile(ArtTile_S3Fonts_SmallText+3,0,0)	; b
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+4,0,0),   make_art_tile(ArtTile_S3Fonts_SmallText+5,0,0)	; c
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+6,0,0),   make_art_tile(ArtTile_S3Fonts_SmallText+7,0,0)	; d
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+8,0,0),   make_art_tile(ArtTile_S3Fonts_SmallText+9,0,0)	; e
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+8,0,0),   make_art_tile(ArtTile_S3Fonts_SmallText+$A,0,0)	; f
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$B,0,0),  make_art_tile(ArtTile_S3Fonts_SmallText+5,0,0)	; g
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$C,0,0),  make_art_tile(ArtTile_S3Fonts_SmallText+1,0,0)	; h
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$D,0,0),  make_art_tile(ArtTile_S3Fonts_SmallText+$E,0,0)	; i
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$F,0,0),  make_art_tile(ArtTile_S3Fonts_SmallText+5,0,0)	; j
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$10,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$11,0,0)	; k
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$12,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$13,0,0)	; l
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$14,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$15,0,0)	; m
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$16,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$17,0,0)	; n
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$18,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+5,0,0)	; o
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$19,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$A,0,0)	; p
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$1A,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$1B,0,0)	; q
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+2,0,0),   make_art_tile(ArtTile_S3Fonts_SmallText+1,0,0)	; r
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$1C,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+5,0,0)	; s
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$1D,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$E,0,0)	; t
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$1E,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+5,0,0)	; u
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$1E,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$1F,0,0)	; v
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$20,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$21,0,0)	; w
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$22,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$17,0,0)	; x
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$23,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$E,0,0)	; y
		dc.w make_art_tile(ArtTile_S3Fonts_SmallText+$24,0,0), make_art_tile(ArtTile_S3Fonts_SmallText+$25,0,0)	; z
S3Credits_PlaneMapLarge:
		dc.w word3_4146C-S3Credits_PlaneMapLarge	; A
		dc.w word3_4147A-S3Credits_PlaneMapLarge	; B
		dc.w word3_41488-S3Credits_PlaneMapLarge	; C
		dc.w word3_41496-S3Credits_PlaneMapLarge	; D
		dc.w word3_414A4-S3Credits_PlaneMapLarge	; E
		dc.w word3_414B2-S3Credits_PlaneMapLarge	; F
		dc.w word3_414C0-S3Credits_PlaneMapLarge	; G
		dc.w word3_414CE-S3Credits_PlaneMapLarge	; H
		dc.w word3_414DC-S3Credits_PlaneMapLarge	; I
		dc.w word3_414E4-S3Credits_PlaneMapLarge	; J
		dc.w word3_414EC-S3Credits_PlaneMapLarge	; K
		dc.w word3_414FA-S3Credits_PlaneMapLarge	; L
		dc.w word3_41502-S3Credits_PlaneMapLarge	; M
		dc.w word3_41516-S3Credits_PlaneMapLarge	; N
		dc.w word3_41524-S3Credits_PlaneMapLarge	; O
		dc.w word3_41538-S3Credits_PlaneMapLarge	; P
		dc.w word3_41546-S3Credits_PlaneMapLarge	; Q
		dc.w word3_4155A-S3Credits_PlaneMapLarge	; R
		dc.w word3_41568-S3Credits_PlaneMapLarge	; S
		dc.w word3_41576-S3Credits_PlaneMapLarge	; T
		dc.w word3_41584-S3Credits_PlaneMapLarge	; U
		dc.w word3_41592-S3Credits_PlaneMapLarge	; V
		dc.w word3_415A0-S3Credits_PlaneMapLarge	; W
		dc.w word3_415B4-S3Credits_PlaneMapLarge	; X
		dc.w word3_415C2-S3Credits_PlaneMapLarge	; Y
		dc.w word3_415D0-S3Credits_PlaneMapLarge	; Z
		dc.w word3_415DE-S3Credits_PlaneMapLarge	; .
		dc.w word3_415E6-S3Credits_PlaneMapLarge	; (
		dc.w word3_415F4-S3Credits_PlaneMapLarge	; )
		dc.w word3_41602-S3Credits_PlaneMapLarge	; space
word3_4146C:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText,1,0),           make_art_tile(ArtTile_S3Fonts_BigText+1,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+2,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+3,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+4,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+3,1,0)
word3_4147A:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+5,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+6,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+7,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+8,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+9,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+$A,1,0)
word3_41488:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$B,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$C,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$D,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$F,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$10,1,0)
word3_41496:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$11,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$B,1,0)|$800,   make_art_tile(ArtTile_S3Fonts_BigText+$12,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$D,1,0)|$800,   make_art_tile(ArtTile_S3Fonts_BigText+$13,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$F,1,0)|$800
word3_414A4:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$14,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$15,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+4,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$16,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$17,1,0)
word3_414B2:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$14,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$15,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+4,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+4,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0)
word3_414C0:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$18,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$19,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$1A,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+4,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+$1B,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$1C,1,0)
word3_414CE:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$1D,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$1E,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+4,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+3,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+4,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+3,1,0)
word3_414DC:	dc.w 1-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$1F,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$12,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$12,1,0)
word3_414E4:	dc.w 1-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$20,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+3,1,0)|$800,    make_art_tile(ArtTile_S3Fonts_BigText+$21,1,0)
word3_414EC:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$22,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$23,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$24,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$25,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$26,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$27,1,0)
word3_414FA:	dc.w 1-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$1F,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$12,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$28,1,0)
word3_41502:	dc.w 3-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$29,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$2A,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$2B,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$2C,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$2D,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$2E,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$2C,1,0)|$1800, make_art_tile(ArtTile_S3Fonts_BigText+$2F,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$30,1,0)
word3_41516:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$31,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$1E,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$12,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+3,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+$12,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+3,1,0)
word3_41524:	dc.w 3-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$32,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$33,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$32,1,0)|$800
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$1A,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$1A,1,0)|$800
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$34,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$35,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$34,1,0)|$800
word3_41538:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$36,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$37,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+7,1,0)|$1000
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+8,1,0)|$1000,   make_art_tile(ArtTile_S3Fonts_BigText+$38,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0)
word3_41546:	dc.w 3-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$32,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$33,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$32,1,0)|$800
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$1A,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$1A,1,0)|$800
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$34,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$39,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$3A,1,0)
word3_4155A:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$36,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$37,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+7,1,0)|$1000
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+8,1,0)|$1000,   make_art_tile(ArtTile_S3Fonts_BigText+$3B,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$3C,1,0)
word3_41568:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$3D,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$3E,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$3F,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$40,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$41,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$42,1,0)
word3_41576:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$43,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$3E,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+4,1,0)|$800
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+4,1,0)|$800,    make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0)
word3_41584:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$44,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$45,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$46,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$47,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$48,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$49,1,0)
word3_41592:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$4A,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$4B,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$2C,1,0)|$1000
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$4C,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$4D,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$4E,1,0)
word3_415A0:	dc.w 3-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$4A,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$4F,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$50,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$2C,1,0)|$1000, make_art_tile(ArtTile_S3Fonts_BigText+$2D,1,0)|$1000, make_art_tile(ArtTile_S3Fonts_BigText+$2E,1,0)|$1000
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$4D,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$51,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$52,1,0)
word3_415B4:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$53,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$54,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$55,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$55,1,0)|$800,  make_art_tile(ArtTile_S3Fonts_BigText+$56,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$57,1,0)
word3_415C2:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$58,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$59,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+3,1,0)|$800
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+3,1,0)|$800,    make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0)
word3_415D0:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$5A,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$5B,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$5C,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$5D,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$5E,1,0)
word3_415DE:	dc.w 1-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+6,1,0),         make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$5F,1,0)
word3_415E6:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$60,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$61,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$62,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0),        make_art_tile(ArtTile_S3Fonts_BigText+$63,1,0),       make_art_tile(ArtTile_S3Fonts_BigText+$64,1,0)
word3_415F4:	dc.w 2-1
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$61,1,0)|$800,  make_art_tile(ArtTile_S3Fonts_BigText+$60,1,0)|$800,  make_art_tile(ArtTile_S3Fonts_BigText+$E,1,0)
		dc.w make_art_tile(ArtTile_S3Fonts_BigText+$62,1,0)|$800,  make_art_tile(ArtTile_S3Fonts_BigText+$64,1,0)|$800,  make_art_tile(ArtTile_S3Fonts_BigText+$63,1,0)|$800
word3_41602:	dc.w 1-1
		dc.w     0,     0,     0
Pal_Ending:
		binclude "General/Ending/Palettes/S3 Ending.bin"
		even
Pal_EndingS3Logo:
		binclude "General/Ending/Palettes/S3 Logo.bin"
		even
Pal_EndingEyecatchKnuckles:
		binclude "General/Ending/Palettes/S3 Knuckles Eyecatch.bin"
		even
Pal_EndingS3LogoFlash:
		binclude "General/Ending/Palettes/S3 Logo Flash.bin"
		even
Map_EndingGraphics:
		include "General/Ending/Map - S3 Ending Graphics.asm"
ChildObjDat_4192A:
		dc.w 1-1
		dc.l loc3_40854
		dc.b  $10,   8
AniRaw_41932:
		dc.b   $F,   1,   2, $FC
AniRaw_41936:
		dc.b    7,   1,   1,   3,   4
		dc.b  $F8, .jump-AniRaw_41936

.jump:
		dc.b  $7F,   4,   4, $FC
AniRaw_41941:
		dc.b   $F,  $A,  $B, $FC
AniRaw_41945:
		dc.b    7,   5,   6,   7,   8,   9, $FC
AniRaw_4194C:
		dc.b   $F,  $C,  $D, $FC
AniRaw_41950:
		dc.b   $E, $1F,  $E, $1F,  $F,   7, $10,   0, $F4
AniRaw_41959:
		dc.b  $10, $1F,  $F,   7,  $E,   0, $F4
		even
ArtNem_EndingGraphics:
		binclude "General/Ending/Nemesis Art/S3 Ending Graphics.nem"
		even
	else
		; All of this was blanked out in Sonic 3 & Knuckles, though it evidently
		; existed in Sonic 3C builds of the game.
		rts
	endif