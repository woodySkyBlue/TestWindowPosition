object FormMain: TFormMain
  Left = 0
  Top = 0
  Margins.Left = 5
  Margins.Top = 5
  Margins.Right = 5
  Margins.Bottom = 5
  Caption = 'FormMain'
  ClientHeight = 344
  ClientWidth = 578
  Color = clBtnFace
  Constraints.MinHeight = 300
  Constraints.MinWidth = 500
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -18
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 144
  DesignSize = (
    578
    344)
  TextHeight = 25
  object ButtonUpdateAppPosition: TButton
    Left = 373
    Top = 12
    Width = 195
    Height = 38
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Anchors = [akTop, akRight]
    Caption = #30011#38754#20301#32622#35373#23450
    TabOrder = 0
    OnClick = ButtonUpdateAppPositionClick
  end
  object CheckListBoxApp: TCheckListBox
    Left = 0
    Top = 60
    Width = 578
    Height = 223
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Align = alBottom
    Anchors = [akLeft, akTop, akRight, akBottom]
    ItemHeight = 25
    TabOrder = 1
    OnMouseDown = CheckListBoxAppMouseDown
    ExplicitTop = 59
    ExplicitWidth = 938
    ExplicitHeight = 420
  end
  object PanelBottom: TPanel
    Left = 0
    Top = 283
    Width = 578
    Height = 61
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    ExplicitTop = 481
    DesignSize = (
      578
      61)
    object ButtonSaveAppPosition: TButton
      Left = 373
      Top = 12
      Width = 195
      Height = 38
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Anchors = [akTop, akRight]
      Caption = #12450#12503#12522#34920#31034#20301#32622#12398#35352#25014
      TabOrder = 0
      OnClick = ButtonSaveAppPositionClick
    end
  end
  object ButtonCheckAll: TButton
    Left = 0
    Top = 12
    Width = 113
    Height = 38
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = #20840#12390#12434#36984#25246
    TabOrder = 3
    OnClick = ButtonCheckAllClick
  end
  object ButtonUnCheckAll: TButton
    Left = 123
    Top = 12
    Width = 113
    Height = 38
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    Caption = #36984#25246#35299#38500
    TabOrder = 4
    OnClick = ButtonUnCheckAllClick
  end
end
