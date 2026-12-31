; called when the SA-1 starts

pushpc

org $00BBCC
  JSL init

pullpc

init:
  LDA #$0000
  STA !custom_menu_enabled
  STA !is_warping
  STA !sa1_stack_pointer_restore

  ; set main menu cursor to zero if it is an invalid range
  LDA !custom_menu_main_cursor
  CMP #$0009
  BCC +
  LDA #$0000
  STA !custom_menu_main_cursor
  +

  ; set custom colors to zero if they are in an invalid range
  LDA !toggle_custom_colors
  CMP #$000A
  BCC +
  LDA #$0000
  STA !toggle_custom_colors
  +

  ; set mww ability route to zero if it is in an invalid range
  SEP #$30
  LDA !mww_ability_route
  CMP #$04
  BCC +
  STZ !mww_ability_route
  + 

  ; set audio setting for menu display (0=stereo, 1=mono, 2=no music)
  LDA #$02
  LDX !mute_toggle
  CPX #$01
  BEQ +
    DEC A
    LDX !stereo_mono_savedata
    CPX #$01
    BEQ ++
      DEC A
    ++
  +
  STA !audio_setting
  REP #$30

  ; set screen flash to zero if it is in an invalid range (for menu display)
  LDA !toggle_screen_flash
  CMP #$0002
  BCC +
  LDA #$0000
  STA !toggle_screen_flash
  +

  ; set sa-1 adjustment to zero if it is in an invalid range
  LDA !sa1_adjustment
  CMP #$0013
  BCC +
  LDA #$0000
  +
  AND #$FFFE
  STA !sa1_adjustment
  ; halve it for menu display
  LSR A
  STA !sa1_adjustment_menu

  ; decide whether to boot into original title screen or corkboard
  LDA !autoboot_corkboard
  ; check if it is above 2 (most likely on first boot)
  SEP #$30
  CMP #$02
  BCC +
  LDA #$00
  STA !autoboot_corkboard
  +
  STA !game_mode

  ; load in file 1 save data if we're autobooting to corkboard
  LDA !autoboot_corkboard
  BEQ .skip_save_load
  REP #$20
  LDA #$BDDD
  STA !RNG
  LDY #$00
  JSL $00EBE8

  ; load corkboard cursor
  LDA $7F06
  AND #$00FF
  CMP #$00FF
  BNE +
  LDA #$0000
  + STA $7A8F

  JSL $CAB827

  .skip_save_load:
  
  REP #$30

  ; code which was replaced
  JSL $0084BE

  ; return
  RTL
