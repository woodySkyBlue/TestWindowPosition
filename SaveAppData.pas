unit SaveAppData;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.PsAPI, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Mask, Vcl.ExtCtrls, Vcl.ComCtrls;

const
  // カスタムメッセージ: フックからフォームへ情報を非同期で渡す
  WM_APP_SETAPPDATA = WM_APP + 1;

type
  TFormSaveAppData = class(TForm)
    PageControl: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    Label1: TLabel;
    Label2: TLabel;
    ButtonOK: TButton;
    TabSheet3: TTabSheet;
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
    ButtonSave: TButton;
    procedure ButtonSaveClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private 宣言 }
    FIgnreList: TStringList;
    FTitle, FClassCaption, FExeName: string;
    FWindowRect: Winapi.Windows.TRect;
    function TryGetTitle(AHandle: hWnd; var ATitle: string): Boolean;
    function TryGetClassName(AHandle: hWnd; var AName: string): Boolean;
    function TryGetExeName(AHandle: hWnd; var AName: string): Boolean;
    function TryGetAppInfo(AHandle: hWnd; var ATitle, AClassName, AExeName: string): Boolean; overload;
    procedure ProcUnHook;
    procedure ProcSetAppData(AHandle: hWnd; ATitle, AClassName, AExeName: string);
    // フックから非同期で情報を受け取るためのメッセージハンドラ
    procedure WMSetAppData(var Msg: TMessage); message WM_APP_SETAPPDATA;
  public
    { Public 宣言 }
    property Title: string read FTitle;
    property ClassCaption: string read FClassCaption;
    property ExeName: string read FExeName;
    property WindowRect: Winapi.Windows.TRect read FWindowRect;
  end;

var
  FormSaveAppData: TFormSaveAppData;

implementation

{$R *.dfm}

uses Main, UnitUtils;

// ヘルパ: ウィンドウを可能な限りフォアグラウンド/アクティブにする
//procedure ForceActivateWindow(AHandle: HWND);
//var
//  FG, NextFG: HWND;
//  ForeThreadID, ThisThreadID: DWORD;
//  TryCount: Integer;
//begin
//  if AHandle = 0 then Exit;
//
//  // 短いループで複数回試す（いきなり諦めない）
//  for TryCount := 1 to 3 do begin
//    // 可視化/復元
//    if not IsWindowVisible(AHandle) then ShowWindow(AHandle, SW_SHOW);
//    if IsIconic(AHandle) then ShowWindow(AHandle, SW_RESTORE);
//
//    // まず通常の API を試す
//    if SetForegroundWindow(AHandle) then Exit;
//
//    // フォアグラウンドウィンドウのスレッドと入力を付け替えて試す
//    FG := GetForegroundWindow;
//    if FG <> 0 then begin
//      ForeThreadID := GetWindowThreadProcessId(FG, nil);
//      ThisThreadID := GetCurrentThreadId;
//      if (ForeThreadID <> 0) and (ForeThreadID <> ThisThreadID) then begin
//        AttachThreadInput(ForeThreadID, ThisThreadID, True);
//        try
//          if SetForegroundWindow(AHandle) then Exit;
//        finally
//          AttachThreadInput(ForeThreadID, ThisThreadID, False);
//        end;
//      end;
//    end;
//
//    // トップモスト一時化トリック
//    SetWindowPos(AHandle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE);
//    Sleep(20);
//    SetWindowPos(AHandle, HWND_NOTOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE);
//
//    // もう一度試す
//    if SetForegroundWindow(AHandle) then Exit;
//
//    // またはトップへ上げる
//    BringWindowToTop(AHandle);
//
//    // 少し待ってから再試
//    Sleep(30);
//    Application.ProcessMessages;
//  end;
//end;

type
  // https://learn.microsoft.com/ja-jp/windows/win32/api/winuser/ns-winuser-kbdllhookstruct
  PKBDLLHOOKSTRUCT = ^KBDLLHOOKSTRUCT;
  KBDLLHOOKSTRUCT = record
    vkCode: DWORD;   // 仮想キーコード
    scanCode: DWORD; // キーのハードウェアスキャンコード
    flags: DWORD;    // イベントフラグ
    time: DWORD;     // イベントのタイムスタンプ
    dwExtraInfo: ULONG_PTR; // 追加情報
  end;

var
  hHook: Winapi.Windows.HHOOK;

type
  // フックからメインスレッドへ渡すための軽量レコード
  PAppInfo = ^TAppInfo;
  TAppInfo = record
    Handle: HWND;
    Title: PWideChar;
    ClassName: PWideChar;
    ExeName: PWideChar;
  end;

const
  LLKHF_INJECTED = $00000010;



function TFormSaveAppData.TryGetTitle(AHandle: hWnd; var ATitle: string): Boolean;
var
  FTitle: array[0..MAX_PATH-1] of char;
begin
  Result := False;
  // アプリケーションのタイトル取得
  FillChar(FTitle, SizeOf(FTitle), #0);
  if GetWindowText(AHandle, @FTitle, MAX_PATH) <> 0 then begin
    ATitle := FTitle;
    Result := True;
  end;
end;

function TFormSaveAppData.TryGetClassName(AHandle: hWnd; var AName: string): Boolean;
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

function TFormSaveAppData.TryGetExeName(AHandle: hWnd; var AName: string): Boolean;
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

function TFormSaveAppData.TryGetAppInfo(AHandle: hWnd; var ATitle, AClassName, AExeName: string): Boolean;
begin
  Result := TryGetTitle(AHandle, ATitle) and TryGetClassName(AHandle, AClassName) and TryGetExeName(AHandle, AExeName);
end;

function KeyHookProc(nCode: Integer; wParam: WPARAM; lParam: LPARAM): LRESULT; stdcall;
var
  p: PKBDLLHOOKSTRUCT;
  FTitle, FClassName, FExeName: string;
begin
  Result := CallNextHookEx(hHook, nCode, wParam, lParam);
  // nCode が負のときはフックチェーンを介して次のフックに処理を渡す必要がある
  if (nCode < 0) then Exit;
  // lParam値をPKBDLLHOOKSTRUCT型のポインタ型に変換
  p := PKBDLLHOOKSTRUCT(lParam);
  // 自身が生成した入力は無視する（注: Injectedフラグの確認）
  if (p^.flags and LLKHF_INJECTED) <> 0 then Exit;
  if (GetAsyncKeyState(VK_SHIFT) and $8000) <> 0 then begin
    // Shiftキーをクリックしたとき
    if (wParam = WM_KEYUP) or (wParam = WM_SYSKEYUP) then begin
      // Shiftキーを離したとき
      var FHandle := GetForegroundWindow;
      if Assigned(FormSaveAppData) and (FormSaveAppData.Handle <> 0)
          and FormSaveAppData.TryGetAppInfo(FHandle, FTitle, FClassName, FExeName) then begin
        // フック内では重い処理やUI操作を行わず、メインスレッドへ非同期に通知する
        var PInfo := PAppInfo(AllocMem(SizeOf(TAppInfo)));
        PInfo^.Handle := FHandle;
        PInfo^.Title := StrNew(PWideChar(FTitle));
        PInfo^.ClassName := StrNew(PWideChar(FClassName));
        PInfo^.ExeName := StrNew(PWideChar(FExeName));
        if not PostMessage(FormSaveAppData.Handle, WM_APP_SETAPPDATA, NativeUInt(Pointer(PInfo)), 0) then begin
          if PInfo^.Title <> nil then StrDispose(PInfo^.Title);
          if PInfo^.ClassName <> nil then StrDispose(PInfo^.ClassName);
          if PInfo^.ExeName <> nil then StrDispose(PInfo^.ExeName);
          FreeMem(PInfo);
        end;
      end;
    end;
  end;
end;

procedure TFormSaveAppData.WMSetAppData(var Msg: TMessage);
begin
  // グローバル（キーボード）フックの解除
  ProcUnHook;
  // メインスレッドで受け取り、文字列へコピーしてから解放する
  // 送信側で WPARAM に入れているので WParam を使って復元する
  var P := PAppInfo(Pointer(Msg.WParam));
  if P = nil then Exit;
  try
    Self.FTitle := P.Title;
    Self.FClassCaption := P.ClassName;
    Self.FExeName := P.ExeName;
    ProcSetAppData(P^.Handle, Self.FTitle, Self.FClassCaption, Self.FExeName);
//    SetForegroundWindow(Handle);
//    // 識別用アプリケーション名入力ボックスをアクティブにする
//    LabeledEditAppName.SetFocus;
    try
      // OS にフォアグラウンド権限があれば SetForegroundWindow が成功する
      // フォームをフォアグラウンドにしようとします。失敗した場合は
      // Windows のフォアグラウンド制御規則を回避するために追加の方法を試みます。
      if not SetForegroundWindow(Handle) then begin
        // このプロセスがフォアグラウンドにできるよう許可を試みます（状況により有効）。
        AllowSetForegroundWindow(GetCurrentProcessId);
        // 失敗する場合は Foreground ウィンドウのスレッドと入出力を共有して試す
        var FG := GetForegroundWindow;
        if FG <> 0 then begin
          var ForeThreadID := GetWindowThreadProcessId(FG, nil);
          var ThisThreadID := GetCurrentThreadId;
          if ForeThreadID <> 0 then begin
            AttachThreadInput(ForeThreadID, ThisThreadID, True);
            try
              SetForegroundWindow(Handle);
            finally
              AttachThreadInput(ForeThreadID, ThisThreadID, False);
            end;
          end;
        end;
      end;
      // 識別用アプリケーション名入力ボックスをアクティブにする
      LabeledEditAppName.SetFocus;
    except
      // フォアグラウンドに出来ないケースは許容（例えば別セキュリティ制約） — 失敗は無視
    end;
  finally
    if P.Title <> nil then StrDispose(P.Title);
    if P.ClassName <> nil then StrDispose(P.ClassName);
    if P.ExeName <> nil then StrDispose(P.ExeName);
    FreeMem(P);
  end;
end;

//procedure TFormSaveAppData.WMSetAppData(var Msg: TMessage);
//
//var
//  P: PAppInfo;
//  sTitle, sClass, sExe: string;
//begin
//  // メインスレッドで受け取り、文字列へコピーしてから解放する
//  // 送信側で WPARAM に入れているので WParam を使って復元する
//  P := PAppInfo(Pointer(Msg.WParam));
//  if P = nil then Exit;
//  try
//    sTitle := P.Title;
//    sClass := P.ClassName;
//    sExe := P.ExeName;
//    ProcSetAppData(P^.Handle, sTitle, sClass, sExe);
//
//    // フォームを前面に出してアクティブにする試み
//    try
//      // 非表示なら表示、最小化なら復元
//      if not Visible then
//        Show;
//      if IsIconic(Handle) then
//        ShowWindow(Handle, SW_RESTORE);
//
//      // まずは VCL 側で前面へ
//      BringToFront;
//
//      // OS にフォアグラウンド権限があれば SetForegroundWindow が成功する
//      // フォームをフォアグラウンドにしようとします。失敗した場合は
//      // Windows のフォアグラウンド制御規則を回避するために追加の方法を試みます。
//      if not SetForegroundWindow(Handle) then begin
//        // このプロセスがフォアグラウンドにできるよう許可を試みます（状況により有効）。
//        AllowSetForegroundWindow(GetCurrentProcessId);
//        // 失敗する場合は Foreground ウィンドウのスレッドと入出力を共有して試す
//        var FG := GetForegroundWindow;
//        if FG <> 0 then begin
//          var ForeThreadID := GetWindowThreadProcessId(FG, nil);
//          var ThisThreadID := GetCurrentThreadId;
//          if ForeThreadID <> 0 then begin
//            AttachThreadInput(ForeThreadID, ThisThreadID, True);
//            try
//              SetForegroundWindow(Handle);
//            finally
//              AttachThreadInput(ForeThreadID, ThisThreadID, False);
//            end;
//          end;
//        end;
//      end;
//
//      // それでも前面に出ていない場合は、一時的にウィンドウを最前面にしてから元に戻す
//      if GetForegroundWindow <> Handle then begin
//        try
//          // Ensure visible/restored
//          if not Visible then Show;
//          if IsIconic(Handle) then ShowWindow(Handle, SW_RESTORE);
//
//          // 一時的にトップモストに設定し（前面へ）、その後解除する — 多くの場合、前面に来ます
//          SetWindowPos(Handle, HWND_TOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
//          SetWindowPos(Handle, HWND_NOTOPMOST, 0, 0, 0, 0, SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW);
//
//          // 再度前面に移動し、フォアグラウンド化を試みます
//          BringWindowToTop(Handle);
//          SetForegroundWindow(Handle);
//        except
//          // 失敗しても問題ないので無視します
//        end;
//      end;
//
//      // 最後に OS / VCL 両方でアクティブ化（フォアグラウンド取得を強化）
//      ForceActivateWindow(Handle);
//      SetActiveWindow(Handle);
//      // 新規登録ページ（ActivePageIndex = 2）の場合はテキストボックスへ明示的にフォーカス
//      // を与えて、キーボード入力ができるようにする。
//      if PageControl.ActivePageIndex = 2 then begin
//        if Assigned(LabeledEditAppName) and LabeledEditAppName.Visible and LabeledEditAppName.Enabled then
//          LabeledEditAppName.SetFocus;
//      end
//      else begin
//        // それ以外はフォーム自体にフォーカス
//        SetFocus;
//      end;
//      // それでもタイトルバーがアクティブ色になっていない場合はタスクバー／ウィンドウを点滅させて
//      // ユーザーの注意を促す（SetForegroundWindow が環境によって拒否されることがあるための代替手段）
//      if GetForegroundWindow <> Handle then begin
//        var fw: TFlashWInfo;
//        fw.cbSize := SizeOf(fw);
//        fw.hwnd := Handle;
//        // ウィンドウ本体とタスクトレイの両方を点滅
//        fw.dwFlags := FLASHW_ALL;
//        fw.uCount := 3; // 点滅回数
//        fw.dwTimeout := 0;
//        FlashWindowEx(fw);
//      end;
//    except
//      // フォアグラウンドに出来ないケースは許容（例えば別セキュリティ制約） — 失敗は無視
//    end;
//  finally
//    if P.Title <> nil then
//      StrDispose(P.Title);
//    if P.ClassName <> nil then
//      StrDispose(P.ClassName);
//    if P.ExeName <> nil then
//      StrDispose(P.ExeName);
//    FreeMem(P);
//  end;
//end;

procedure TFormSaveAppData.ProcSetAppData(AHandle: hWnd; ATitle, AClassName, AExeName: string);
begin
  if FIgnreList.IndexOf(AExeName) < 0 then begin
    // 除外Exe名ファイルにExe名が登録されていない
    GetWindowRect(AHandle, Self.FWindowRect);
    if FormMain.FWindowManager.IsApplicationExist(AClassName, AExeName) then begin
      // 登録済みのアプリケーション→アプリの表示位置を更新
      FormMain.FWindowManager.Update(AClassName, AExeName, Self.FWindowRect);
      PageControl.ActivePageIndex := 1;
    end
    else begin
      // 未登録アプリケーション
      LabelTitle.Caption := ATitle;
      LabelClassName.Caption := AClassName;
      LabelExeName.Caption := AExeName;
      PageControl.ActivePageIndex := 2;
    end;
  end;
end;

procedure TFormSaveAppData.ProcUnHook;
begin
  if hHook <> 0 then begin
    UnhookWindowsHookEx(hHook);
    hHook := 0;
  end;
end;

procedure TFormSaveAppData.FormCreate(Sender: TObject);
const
  IGNORE_NAME = 'IgnoreList.txt';
begin
  PageControl.ActivePageIndex := 0;
  FIgnreList := TStringList.Create;
  if FileExists(IGNORE_NAME) then
    FIgnreList.LoadFromFile(IGNORE_NAME);
  FIgnreList.CaseSensitive := False;
  // フックを登録（グローバルにキーボードを監視）
  if hHook = 0 then
    hHook := SetWindowsHookEx(WH_KEYBOARD_LL, @KeyHookProc, HInstance, 0)
  else
    RaiseLastOSError;
end;

procedure TFormSaveAppData.FormDestroy(Sender: TObject);
begin
  FIgnreList.Free;
  ProcUnHook;
end;

procedure TFormSaveAppData.ButtonSaveClick(Sender: TObject);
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
  ModalResult := mrYes;
end;

end.
