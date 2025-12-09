unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  PsAPI, UnitWindowPosition, Vcl.CheckLst, Vcl.ExtCtrls;

type
  TFormMain = class(TForm)
    ButtonUpdateAppPosition: TButton;
    CheckListBoxApp: TCheckListBox;
    PanelBottom: TPanel;
    ButtonSaveAppPosition: TButton;
    ButtonCheckAll: TButton;
    ButtonUnCheckAll: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ButtonUpdateAppPositionClick(Sender: TObject);
    procedure ButtonSaveAppPositionClick(Sender: TObject);
    procedure CheckListBoxAppMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ButtonCheckAllClick(Sender: TObject);
    procedure ButtonUnCheckAllClick(Sender: TObject);
  private
    FIgnreList: TStringList;
    function TryGetAppInfo(AHandle: hWnd; var AClassName, AExeName: string): Boolean; overload;
    function TryGetClassName(AHandle: hWnd; var AName: string): Boolean;
    function TryGetExeName(AHandle: hWnd; var AName: string): Boolean;
    procedure ProcUpdateMemoAppList;
    procedure CheckListBoxAppDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
  public
    FWindowManager: TWindowManager;
  end;

  function EnumWindowProc(AHandle: hWnd; lPalam: LPARAM): Boolean; stdcall;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

uses
  SaveAppData, UnitUtils;

function EnumWindowProc(AHandle: hWnd; lPalam: LPARAM): Boolean; stdcall;
// アプリケーション表示位置を変更
var
  FClassName, FExeName: string;
begin
  if FormMain.TryGetAppInfo(AHandle, FClassName, FExeName) and IsWindowVisible(AHandle) then begin
    for var Cnt := 0 to FormMain.FWindowManager.Count-1 do begin
      var F := FormMain.FWindowManager.Data[Cnt];
      // CheckListBoxAppでアプリケーションがチェックされているか確認
      var FIndex := FormMain.CheckListBoxApp.Items.IndexOfObject(F);
      if (FIndex >= 0) and FormMain.CheckListBoxApp.Checked[FIndex]
          and F.IsApplicationExist(FClassName, FExeName) then begin
        var P := F.Position;
        SetWindowPos(AHandle, 0, P.Left, P.Top, P.Width, P.Height, SWP_NOZORDER);
        Break; // マッチしたら検索終了
      end;
    end;
  end;
  Result := True;
end;

procedure TFormMain.FormCreate(Sender: TObject);
const
  IGNORE_NAME = 'IgnoreList.txt';
begin
  FWindowManager := TWindowManager.Create;
  FWindowManager.LoadFromFile(ChangeFileExt(Application.ExeName, '.txt'));
  ProcUpdateMemoAppList;
  FIgnreList := TStringList.Create;
  if FileExists(IGNORE_NAME) then
    FIgnreList.LoadFromFile(IGNORE_NAME);
  FIgnreList.CaseSensitive := False;
  FormMain.FormStyle := fsStayOnTop;
  CheckListBoxApp.Style := lbOwnerDrawFixed;
  CheckListBoxApp.OnDrawItem := CheckListBoxAppDrawItem;
  CheckListBoxApp.OnMouseDown := CheckListBoxAppMouseDown;  // <-- 変更
end;

procedure TFormMain.FormDestroy(Sender: TObject);
begin
  FIgnreList.Free;
  if Assigned(FWindowManager) then begin
    FWindowManager.SaveToFile(ChangeFileExt(Application.ExeName, '.txt'));
    FWindowManager.Free;
  end;
end;

procedure TFormMain.ButtonCheckAllClick(Sender: TObject);
begin
  for var Cnt := 0 to CheckListBoxApp.Count-1 do
    CheckListBoxApp.Checked[Cnt] := True;
end;

procedure TFormMain.ButtonUnCheckAllClick(Sender: TObject);
begin
  for var Cnt := 0 to CheckListBoxApp.Count-1 do
    CheckListBoxApp.Checked[Cnt] := False;
end;

procedure TFormMain.ButtonSaveAppPositionClick(Sender: TObject);
begin
  // アプリケーションの表示位置の保存
  FormSaveAppData := TFormSaveAppData.Create(Application);
  try
    FormSaveAppData.Position := poMainFormCenter;
    FormSaveAppData.ShowModal;
    if FormSaveAppData.ModalResult = mrYes then begin
      var FClassName := FormSaveAppData.ClassCaption;
      var FExeName := FormSaveAppData.ExeName;
      var FRect := FormSaveAppData.WindowRect;
      FWindowManager.Add(FormSaveAppData.LabeledEditAppName.Text, FClassName, FExeName, FRect);
    end;
  finally
    FormSaveAppData.Free;
  end;
  ProcUpdateMemoAppList;
end;

procedure TFormMain.ButtonUpdateAppPositionClick(Sender: TObject);
begin
  // アプリケーションの表示位置の変更
  EnumWindows(@EnumWindowProc, 0);
end;

procedure TFormMain.ProcUpdateMemoAppList;
const
  S = '%s [Left=%d Top=%d Widht=%d Height=%d]';
begin
  CheckListBoxApp.Items.BeginUpdate;
  try
    CheckListBoxApp.Items.Clear;
    for var Cnt := 0 to FWindowManager.Count-1 do begin
      var F := FWindowManager.Data[Cnt];
      var P := F.Position;
      CheckListBoxApp.Items.AddObject(Format(S, [F.AppName, P.Left, P.Top, P.Width, P.Height]), F);
    end;
  finally
    CheckListBoxApp.Items.EndUpdate;
  end;
end;

procedure TFormMain.CheckListBoxAppDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
begin
  var FCheckListBox := TCheckListBox(Control);
  // 背景：常に白で統一（選択状態を無視）
  FCheckListBox.Canvas.Brush.Color := clWindow;
  FCheckListBox.Canvas.FillRect(Rect);
  // テキスト色：黒で統一
  FCheckListBox.Canvas.Font.Color := clBlack;
  // テキスト描画（左端から 20px のオフセット）
  FCheckListBox.Canvas.TextOut(Rect.Left + 20, Rect.Top + 2, FCheckListBox.Items[Index]);
  // フォーカス枠線を上書き（消す）
  FCheckListBox.Canvas.Pen.Color := clWindow;
  FCheckListBox.Canvas.Pen.Width := 1;
  FCheckListBox.Canvas.Brush.Style := bsClear;
  FCheckListBox.Canvas.Rectangle(Rect.Left, Rect.Top, Rect.Right, Rect.Bottom);
end;

procedure TFormMain.CheckListBoxAppMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  var FCheckListBox := TCheckListBox(Sender);
  var FIndex := FCheckListBox.ItemAtPos(Point(X, Y), True);
  if FIndex < 0 then Exit;
  // アイテム矩形を取得し、チェックボックス幅分だけ矩形を切り出す
  var FCheckRect := FCheckListBox.ItemRect(FIndex);
  // チェックボックス幅（DPIスケールに依存）
  var FCheckWidth := GetSystemMetrics(SM_CXMENUCHECK);
  // 余白分を加える（サイズが維持されるように必要に応じて調整）
  Inc(FCheckRect.Right, - (FCheckRect.Right - FCheckRect.Left));
  FCheckRect.Right := FCheckRect.Left + FCheckWidth + 4;
  // チェックボックス以外（行のテキスト領域）をクリックした場合のみ反転
  if not PtInRect(FCheckRect, Point(X, Y)) then
    FCheckListBox.Checked[FIndex] := not FCheckListBox.Checked[FIndex];
end;

function TFormMain.TryGetClassName(AHandle: hWnd; var AName: string): Boolean;
var
  FClassName: array[0..MAX_PATH-1] of char;
begin
  Result := False;
  AName := '';
  // アプリケーションクラス名の取得
  FillChar(FClassName, SizeOf(FClassName), #0);
  if GetClassName(AHandle, FClassName, Length(FClassName)) > 0 then begin
    AName := FClassName;
    Result := True;
  end;
end;

function TFormMain.TryGetExeName(AHandle: hWnd; var AName: string): Boolean;
var
  FId: DWORD;
  FExeName: array[0..MAX_PATH - 1] of Char;
begin
  Result := False;
  AName := '';
  // アプリケーション実行ファイル名の取得
  GetWindowThreadProcessId(AHandle, @FId);
  if FId <> 0 then begin
    var FProc := OpenProcess(PROCESS_QUERY_INFORMATION or PROCESS_VM_READ, False, FId);
    if FProc <> 0 then begin
      try
        if GetModuleFileNameEx(FProc, 0, FExeName, MAX_PATH) > 0 then begin
          // アプリケーションEXE名の取得→登録アプリならフォーム位置を変更
          AName := ExtractFileName(FExeName);
          Result := True;
        end;
      finally
        CloseHandle(FProc);
      end;
    end;
  end;
end;

function TFormMain.TryGetAppInfo(AHandle: hWnd; var AClassName, AExeName: string): Boolean;
begin
  Result := TryGetClassName(AHandle, AClassName) and TryGetExeName(AHandle, AExeName);
end;

end.
