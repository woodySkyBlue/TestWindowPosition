unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  PsAPI, UnitWindowPosition;

type
  TFormMain = class(TForm)
    CheckBoxAddApplication: TCheckBox;
    MemoAppList: TMemo;
    ButtonUpdateAppPosition: TButton;
    ButtonSaveAppPosition: TButton;
    procedure CheckBoxAddApplicationClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ButtonUpdateAppPositionClick(Sender: TObject);
    procedure ButtonSaveAppPositionClick(Sender: TObject);
  private
    FIgnreList: TStringList;
    function TryGetAppInfo(AHandle: hWnd; var ATitle, AClassName, AExeName: string): Boolean; overload;
    function TryGetAppInfo(AHandle: hWnd; var AClassName, AExeName: string): Boolean; overload;
    function TryGetTitle(AHandle: hWnd; var ATitle: string): Boolean;
    function TryGetClassName(AHandle: hWnd; var AName: string): Boolean;
    function TryGetExeName(AHandle: hWnd; var AName: string): Boolean;
    procedure ProcSetAppData(AHandle: hWnd; ATitle, AClassName, AExeName: string);
    procedure ProcUpdateMemoAppList;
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

//type
//  // https://learn.microsoft.com/ja-jp/windows/win32/api/winuser/ns-winuser-kbdllhookstruct
//  PKBDLLHOOKSTRUCT = ^KBDLLHOOKSTRUCT;
//  KBDLLHOOKSTRUCT = record
//    vkCode: DWORD;   // 仮想キーコード
//    scanCode: DWORD; // キーのハードウェアスキャンコード
//    flags: DWORD;    // イベントフラグ
//    time: DWORD;     // イベントのタイムスタンプ
//    dwExtraInfo: ULONG_PTR; // 追加情報
//  end;
//
//var
//  hHook: Winapi.Windows.HHOOK;
//
//const
//  LLKHF_INJECTED = $00000010;


//function KeyHookProc(nCode: Integer; wParam: WPARAM; lParam: LPARAM): LRESULT; stdcall;
//var
//  p: PKBDLLHOOKSTRUCT;
//  FTitle, FClassName, FExeName: string;
//begin
//  Result := CallNextHookEx(hHook, nCode, wParam, lParam);
//  // nCode が負のときはフックチェーンを介して次のフックに処理を渡す必要がある
//  if (nCode < 0) then Exit;
//  // lParam値をPKBDLLHOOKSTRUCT型のポインタ型に変換
//  p := PKBDLLHOOKSTRUCT(lParam);
//  // 自身が生成した入力は無視する（注: Injectedフラグの確認）
//  if (p^.flags and LLKHF_INJECTED) <> 0 then Exit;
//  if (GetAsyncKeyState(VK_SHIFT) and $8000) <> 0 then begin
//    // Shiftキーをクリックしたとき
//    if (wParam = WM_KEYUP) or (wParam = WM_SYSKEYUP) then begin
//      // Shiftキーを離したとき
//      var FHandle := GetForegroundWindow;
//      if FormMain.TryGetAppInfo(FHandle, FTitle, FClassName, FExeName) then
//        FormMain.ProcSetAppData(FHandle, FTitle, FClassName, FExeName);
//    end;
//  end;
//end;

function EnumWindowProc(AHandle: hWnd; lPalam: LPARAM): Boolean;
// アプリケーション表示位置を変更
var
  FClassName, FExeName: string;
begin
  if FormMain.TryGetAppInfo(AHandle, FClassName, FExeName) and IsWindowVisible(AHandle) then begin
    for var Cnt := 0 to FormMain.FWindowManager.Count-1 do begin
      var F := FormMain.FWindowManager.Data[Cnt];
      if F.IsApplicationExist(FClassName, FExeName) then begin
        var P := F.Position;
        SetWindowPos(AHandle, 0, P.Left, P.Top, P.Width, P.Height, SWP_NOZORDER);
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
end;

procedure TFormMain.FormDestroy(Sender: TObject);
begin
  FIgnreList.Free;
  if Assigned(FWindowManager) then begin
    FWindowManager.SaveToFile(ChangeFileExt(Application.ExeName, '.txt'));
    FWindowManager.Free;
  end;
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

procedure TFormMain.ProcSetAppData(AHandle: hWnd; ATitle, AClassName, AExeName: string);
const
  MES = 'アプリケーション表示位置を変更しました。';
  //WM_FORCEACTIVATE = WM_USER + 1;
var
  FRect: Winapi.Windows.TRect;
begin
  if FIgnreList.IndexOf(AExeName) < 0 then begin
    // 除外Exe名ファイルにExe名が登録されていない
    GetWindowRect(AHandle, FRect);
    if FWindowManager.IsApplicationExist(AClassName, AExeName) then begin
      // 登録済みのアプリケーション
      CenterDlg(Self, MES, '情報', TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK]);
      FWindowManager.Update(AClassName, AExeName, FRect);
    end
    else begin
      CenterDlg(Self, '111', '情報', TMsgDlgType.mtInformation, [TMsgDlgBtn.mbOK, TMsgDlgBtn.mbNo]);

      FormSaveAppData := TFormSaveAppData.Create(Application);
      try
        FormSaveAppData.Position := poMainFormCenter;
        FormSaveAppData.LabelTitle.Caption := ATitle;
        FormSaveAppData.LabelClassName.Caption := AClassName;
        FormSaveAppData.LabelExeName.Caption := AExeName;
        FormSaveAppData.WindowState := TWindowState.wsNormal;
        FormSaveAppData.ShowModal;
        Application.ProcessMessages;
        if FormSaveAppData.ModalResult = mrOk then
          FWindowManager.Add(FormSaveAppData.LabeledEditAppName.Text, AClassName, AExeName, FRect);
      finally
        FormSaveAppData.Free;
      end;
    end;
    ProcUpdateMemoAppList;
  end;
end;

procedure TFormMain.ProcUpdateMemoAppList;
const
  S = '%s [Left=%d Top=%d Widht=%d Height=%d]';
begin
  MemoAppList.Clear;
  for var Cnt := 0 to FWindowManager.Count-1 do begin
    var F := FWindowManager.Data[Cnt];
    var P := F.Position;
    MemoAppList.Lines.Add(Format(S, [F.AppName, P.Left, P.Top, P.Width, P.Height]));
  end;
end;

procedure TFormMain.CheckBoxAddApplicationClick(Sender: TObject);
begin
//  if CheckBoxAddApplication.Checked then begin
//    // フックを登録（グローバルにキーボードを監視）
//    if hHook = 0 then
//      hHook := SetWindowsHookEx(WH_KEYBOARD_LL, @KeyHookProc, HInstance, 0)
//    else
//      RaiseLastOSError;
//  end
//  else begin
//    if hHook <> 0 then begin
//      UnhookWindowsHookEx(hHook);
//      hHook := 0;
//    end;
//  end;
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

function TFormMain.TryGetTitle(AHandle: hWnd; var ATitle: string): Boolean;
var
  FTitle: array[0..MAX_PATH-1] of char;
begin
  Result := False;
  // アプリケーションのタイトル取得
  FillChar(FTitle, SizeOf(FTitle), #0);
  if GetWindowText(Handle, @FTitle, MAX_PATH) <> 0 then begin
    ATitle := FTitle;
    Result := True;
  end;
end;

function TFormMain.TryGetAppInfo(AHandle: hWnd; var AClassName, AExeName: string): Boolean;
begin
  Result := TryGetClassName(AHandle, AClassName) and TryGetExeName(AHandle, AExeName);
end;

function TFormMain.TryGetAppInfo(AHandle: hWnd; var ATitle, AClassName, AExeName: string): Boolean;
begin
  Result := TryGetTitle(AHandle, ATitle) and TryGetClassName(AHandle, AClassName) and TryGetExeName(AHandle, AExeName);
end;

end.
