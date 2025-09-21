unit SaveAppData;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Mask, Vcl.ExtCtrls;

type
  TFormSaveAppData = class(TForm)
    LabelHeader: TLabel;
    GroupBoxAppData: TGroupBox;
    LabelTitleCaption: TLabel;
    LabelClassNameCaption: TLabel;
    LabelExeNameCaption: TLabel;
    LabelTitle: TLabel;
    LabelClassName: TLabel;
    LabelExeName: TLabel;
    LabeledEditAppName: TLabeledEdit;
    ButtonCancel: TButton;
    ButtonOK: TButton;
    procedure ButtonOKClick(Sender: TObject);
  private
    { Private 宣言 }
  public
    { Public 宣言 }
  end;

var
  FormSaveAppData: TFormSaveAppData;

implementation

{$R *.dfm}

uses Main, UnitUtils;

procedure TFormSaveAppData.ButtonOKClick(Sender: TObject);
begin
  // 空白チェック
  if LabeledEditAppName.Text = '' then begin
    CenterDlg(Self, '識別名を入力してください。', '警告', mtWarning, [mbOK]);
    LabeledEditAppName.SetFocus;
    Exit;
  end;
  // 既存チェック
  if FormMain.FWindowManager.IsAppNameExist(Trim(LabeledEditAppName.Text)) then begin
    CenterDlg(Self, '識別名は既に登録されています。別の名前を入力してください。', '警告', mtWarning, [mbOK]);
    LabeledEditAppName.SetFocus;
    Exit;
  end;
  // 問題なければダイアログを閉じる
  ModalResult := mrOk;
end;

end.
