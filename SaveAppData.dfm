object FormSaveAppData: TFormSaveAppData
  Left = 0
  Top = 0
  Margins.Left = 5
  Margins.Top = 5
  Margins.Right = 5
  Margins.Bottom = 5
  BorderStyle = bsDialog
  Caption = #12450#12503#12522#12465#12540#12471#12519#12531#12398#30331#37682
  ClientHeight = 404
  ClientWidth = 649
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -18
  Font.Name = 'Meiryo UI'
  Font.Style = []
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  PixelsPerInch = 144
  TextHeight = 23
  object PageControl: TPageControl
    Left = 0
    Top = 0
    Width = 649
    Height = 404
    Margins.Left = 5
    Margins.Top = 5
    Margins.Right = 5
    Margins.Bottom = 5
    ActivePage = TabSheet3
    Align = alClient
    TabOrder = 0
    ExplicitTop = 10
    ExplicitHeight = 411
    object TabSheet1: TTabSheet
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'TabSheet1'
      TabVisible = False
      object Label1: TLabel
        Left = 33
        Top = 60
        Width = 555
        Height = 23
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = #34920#31034#20301#32622#12434#30331#37682#12375#12383#12356#12450#12503#12522#12465#12540#12471#12519#12531#12434#36984#25246#12375#12390#12300'Shift'#12301#12461#12540#12434#25276#12375#12390#12367#12384#12373#12356#12290
      end
    end
    object TabSheet2: TTabSheet
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'TabSheet2'
      ImageIndex = 1
      TabVisible = False
      object Label2: TLabel
        Left = 45
        Top = 60
        Width = 433
        Height = 46
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = #12300'Shift'#12301#12461#12540#12434#25276#12375#12383#12450#12503#12522#12465#12540#12471#12519#12531#12399#26082#12395#30331#37682#12373#12428#12390#12356#12414#12377#12290#13#10#12450#12503#12522#12465#12540#12471#12519#12531#12398#34920#31034#20301#32622#12434#26356#26032#12375#12414#12375#12383#12290
      end
      object ButtonOK: TButton
        Left = 471
        Top = 142
        Width = 113
        Height = 38
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = 'OK'
        ModalResult = 1
        TabOrder = 0
      end
    end
    object TabSheet3: TTabSheet
      Margins.Left = 5
      Margins.Top = 5
      Margins.Right = 5
      Margins.Bottom = 5
      Caption = 'object Label9: TLabel'
      ImageIndex = 2
      TabVisible = False
      object LabelHeader: TLabel
        Left = 10
        Top = 10
        Width = 612
        Height = 69
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = 
          #36984#25246#12375#12383#12450#12503#12522#12465#12540#12471#12519#12531#12434#30331#37682#12375#12414#12377#12363#65311#13#10#30331#37682#12377#12427#22580#21512#12399#12289#35672#21029#29992#12398#12450#12503#12522#12465#12540#12471#12519#12531#21517#12434#20837#21147#12375#12390#12300#30331#37682#12301#12508#12479#12531#12434#25276#12375#12390#12367#12384#12373#12356#12290 +
          #13#10#65288#35672#21029#29992#12398#12450#12503#12522#12465#12540#12471#12519#12531#21517#12399#33258#20998#12364#12431#12363#12426#12420#12377#12356#21517#21069#12434#25351#23450#12375#12390#12367#12384#12373#12356#65289
      end
      object GroupBoxAppData: TGroupBox
        Left = 24
        Top = 115
        Width = 598
        Height = 130
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = #36984#25246#12375#12383#12450#12503#12522#12465#12540#12471#12519#12531#12487#12540#12479
        TabOrder = 0
        object LabelTitleCaption: TLabel
          Left = 24
          Top = 30
          Width = 71
          Height = 23
          Margins.Left = 5
          Margins.Top = 5
          Margins.Right = 5
          Margins.Bottom = 5
          Caption = #12479#12452#12488#12523#65306
        end
        object LabelClassNameCaption: TLabel
          Left = 24
          Top = 60
          Width = 74
          Height = 23
          Margins.Left = 5
          Margins.Top = 5
          Margins.Right = 5
          Margins.Bottom = 5
          Caption = #12463#12521#12473#21517#65306
        end
        object LabelExeNameCaption: TLabel
          Left = 24
          Top = 90
          Width = 70
          Height = 23
          Margins.Left = 5
          Margins.Top = 5
          Margins.Right = 5
          Margins.Bottom = 5
          Caption = 'EXE'#21517#65306
        end
        object LabelTitle: TLabel
          Left = 110
          Top = 30
          Width = 53
          Height = 23
          Margins.Left = 5
          Margins.Top = 5
          Margins.Right = 5
          Margins.Bottom = 5
          Caption = #12479#12452#12488#12523
        end
        object LabelClassName: TLabel
          Left = 110
          Top = 60
          Width = 53
          Height = 23
          Margins.Left = 5
          Margins.Top = 5
          Margins.Right = 5
          Margins.Bottom = 5
          Caption = #12479#12452#12488#12523
        end
        object LabelExeName: TLabel
          Left = 110
          Top = 90
          Width = 53
          Height = 23
          Margins.Left = 5
          Margins.Top = 5
          Margins.Right = 5
          Margins.Bottom = 5
          Caption = #12479#12452#12488#12523
        end
      end
      object LabeledEditAppName: TLabeledEdit
        Left = 24
        Top = 288
        Width = 598
        Height = 31
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        EditLabel.Width = 177
        EditLabel.Height = 23
        EditLabel.Margins.Left = 5
        EditLabel.Margins.Top = 5
        EditLabel.Margins.Right = 5
        EditLabel.Margins.Bottom = 5
        EditLabel.Caption = #35672#21029#29992#12450#12503#12522#12465#12540#12471#12519#12531#21517
        TabOrder = 1
        Text = ''
      end
      object ButtonCancel: TButton
        Left = 374
        Top = 343
        Width = 113
        Height = 38
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = #12461#12515#12531#12475#12523
        ModalResult = 2
        TabOrder = 2
      end
      object ButtonSave: TButton
        Left = 509
        Top = 343
        Width = 113
        Height = 38
        Margins.Left = 5
        Margins.Top = 5
        Margins.Right = 5
        Margins.Bottom = 5
        Caption = #30331#37682
        TabOrder = 3
        OnClick = ButtonSaveClick
      end
    end
  end
end
