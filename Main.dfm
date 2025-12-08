object FormMain: TFormMain
  Left = 0
  Top = 0
  Margins.Left = 5
  Margins.Top = 5
  Margins.Right = 5
  Margins.Bottom = 5
  Caption = 'FormMain'
  ClientHeight = 541
  ClientWidth = 938
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -18
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 144
  DesignSize = (
    938
    541)
  TextHeight = 25
  object MemoAppList: TMemo
    Left = 0
    Top = 465
    Width = 938
    Height = 76
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Align = alBottom
    ScrollBars = ssBoth
    TabOrder = 0
    ExplicitTop = 588
  end
  object ButtonUpdateAppPosition: TButton
    Left = 780
    Top = 10
    Width = 148
    Height = 38
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Anchors = [akTop, akRight]
    Caption = #30011#38754#20301#32622#35373#23450
    TabOrder = 1
    OnClick = ButtonUpdateAppPositionClick
  end
  object ButtonSaveAppPosition: TButton
    Left = 0
    Top = 11
    Width = 195
    Height = 38
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = #12450#12503#12522#34920#31034#20301#32622#12398#35352#25014
    TabOrder = 2
    OnClick = ButtonSaveAppPositionClick
  end
  object CheckListBoxApp: TCheckListBox
    Left = 0
    Top = 59
    Width = 938
    Height = 406
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Align = alBottom
    Anchors = [akLeft, akTop, akRight, akBottom]
    ItemHeight = 26
    TabOrder = 3
    ExplicitHeight = 529
  end
end
