unit UnitWindowPosition;

interface

uses
  Winapi.Windows, System.Classes, System.SysUtils, System.Generics.Collections;

type
  TAddType = (tatAdd, tatOverwirte);

  TFormPosition = record
    Left: Integer;
    Top: Integer;
    Width: Integer;
    Height: Integer;
  end;

  TWindowData = record
  private
    FAppName: string;
    FClassName: string;
    FExeName: string;
    FPosition: TFormPosition;
    function ProcDataToCommaText: string;
  public
    function IsApplicationExist(AClassName, AExeName: string): Boolean;
    function IsAppNameExist(AAppName: string): Boolean;
    procedure SetData(AClassName, AExeName: string; ARect: TRect); overload;
    procedure SetData(AAppName, AClassName, AExeName: string; ARect: TRect); overload;
    procedure SetData(ACommaText: string); overload;
    procedure SaveToList(AList: TStrings);
    property AppName: string read FAppName write FAppName;
    property ClassName: string read FClassName write FClassName;
    property ExeName: string read FExeName write FExeName;
    property Position: TFormPosition read FPosition write FPosition;
  end;

  TWindowManager = class
  private
    FWindowDataList: TList<TWindowData>;
    function GetData(AIndex: Integer): TWindowData;
  public
    constructor Create;
    destructor Destroy; override;
    function IsApplicationExist(AClassName, AExeName: string): Boolean;
    //function Add(AAppName, AClasName, AExeName: string; ARect: TRect): TAddType;
    function Count: Integer;
    function IsAppNameExist(AAppName: string): Boolean;
    procedure Add(AAppName, AClasName, AExeName: string; ARect: TRect);
    procedure Update(AClasName, AExeName: string; ARect: TRect);
    procedure SaveToFile(AFileName: string);
    procedure LoadFromFile(AFileName: string);
    property Data[AIndex: Integer]: TWindowData read GetData;
  end;

implementation

{ TWindowData }

uses UnitUtils;

function TWindowData.IsApplicationExist(AClassName, AExeName: string): Boolean;
begin
  Result := (AClassName = Self.FClassName) and (AExeName = Self.FExeName);
end;

function TWindowData.IsAppNameExist(AAppName: string): Boolean;
begin
  Result := (AAppName = Self.FAppName);
end;

function TWindowData.ProcDataToCommaText: string;
var
  FList: TUnitDataList;
begin
  FList.Clear;
  FList.Add(Self.FAppName);
  FList.Add(Self.FClassName);
  FList.Add(Self.FExeName);
  FList.Add(Self.FPosition.Left);
  FList.Add(Self.FPosition.Top);
  FList.Add(Self.FPosition.Width);
  FList.Add(Self.FPosition.Height);
  Result := FList.CommaText;
end;

procedure TWindowData.SaveToList(AList: TStrings);
begin
  AList.Add(ProcDataToCommaText);
end;

procedure TWindowData.SetData(ACommaText: string);
begin
  // ACommaText = [識別App名],[クラス名],[EXE名],[左位置],[上位置],[幅],[高さ]
  if SplitCount(ACommaText) = 7 then begin
    Self.FAppName := Split(ACommaText, 0);
    Self.FClassName := Split(ACommaText, 1);
    Self.FExeName := Split(ACommaText, 2);
    Self.FPosition.Left := StrToIntDef(Split(ACommaText, 3), 0);
    Self.FPosition.Top := StrToIntDef(Split(ACommaText, 4), 0);
    Self.FPosition.Width := StrToIntDef(Split(ACommaText, 5), 600);
    Self.FPosition.Height := StrToIntDef(Split(ACommaText, 6), 400);
  end;
end;

procedure TWindowData.SetData(AClassName, AExeName: string; ARect: TRect);
begin
  Self.FClassName := AClassName;
  Self.FExeName := AExeName;
  Self.FPosition.Left := ARect.Left;
  Self.FPosition.Top := ARect.Top;
  Self.FPosition.Width := ARect.Width;
  Self.FPosition.Height := ARect.Height;
end;

procedure TWindowData.SetData(AAppName, AClassName, AExeName: string; ARect: TRect);
begin
  Self.FAppName := AAppName;
  Self.SetData(AClassName, AExeName, ARect);
end;

{ TWindowManager }

constructor TWindowManager.Create;
begin
  FWindowDataList := TList<TWindowData>.Create;
end;

destructor TWindowManager.Destroy;
begin
  if Assigned(FWindowDataList) then FWindowDataList.Free;
  inherited;
end;

function TWindowManager.GetData(AIndex: Integer): TWindowData;
begin
  Result.ClassName := '';
  Result.ExeName := '';
  if (AIndex >= 0) and (AIndex < Self.FWindowDataList.Count) then
    Result := Self.FWindowDataList[AIndex];
end;

function TWindowManager.IsApplicationExist(AClassName, AExeName: string): Boolean;
begin
  Result := False;
  for var Cnt := 0 to Self.FWindowDataList.Count-1 do begin
    if Self.FWindowDataList[Cnt].IsApplicationExist(AClassName, AExeName) then begin
      Result := True;
      Exit;
    end;
  end;
end;

function TWindowManager.IsAppNameExist(AAppName: string): Boolean;
begin
  Result := False;
  for var Cnt := 0 to Self.FWindowDataList.Count-1 do begin
    if Self.FWindowDataList[Cnt].IsAppNameExist(AAppName) then begin
      Result := True;
      Exit;
    end;
  end;
end;

//function TWindowManager.Add(AAppName, AClasName, AExeName: string; ARect: TRect): TAddType;
//var
//  FData: TWindowData;
//begin
//  Result := tatAdd;
//  for var Cnt := 0 to Self.FWindowDataList.Count-1 do begin
//    if Self.FWindowDataList[Cnt].IsApplicationExist(AClasName, AExeName) then begin
//      // アプリが登録されているとき
//      FData := Self.FWindowDataList[Cnt];
//      FData.SetData(AAppName, AClasName, AExeName, ARect);
//      Self.FWindowDataList[Cnt] := FData;
//      Result := tatOverwirte;
//      Exit;
//    end;
//  end;
//  // アプリが登録されていないとき
//  FData.SetData(AAppName, AClasName, AExeName, ARect);
//  Self.FWindowDataList.Add(FData);
//end;

function TWindowManager.Count: Integer;
begin
  Result := Self.FWindowDataList.Count;
end;

procedure TWindowManager.Add(AAppName, AClasName, AExeName: string; ARect: TRect);
var
  FData: TWindowData;
begin
  FData.SetData(AAppName, AClasName, AExeName, ARect);
  Self.FWindowDataList.Add(FData);
end;

procedure TWindowManager.Update(AClasName, AExeName: string; ARect: TRect);
var
  FData: TWindowData;
begin
  for var Cnt := 0 to Self.FWindowDataList.Count-1 do begin
    if Self.FWindowDataList[Cnt].IsApplicationExist(AClasName, AExeName) then begin
      // アプリが登録されているとき
      FData := Self.FWindowDataList[Cnt];
      FData.SetData(AClasName, AExeName, ARect);
      Self.FWindowDataList[Cnt] := FData;
      Exit;
    end;
  end;
end;

procedure TWindowManager.LoadFromFile(AFileName: string);
var
  FData: TWindowData;
begin
  if FileExists(AFileName) then begin
    Self.FWindowDataList.Clear;
    var FList := TStringList.Create;
    try
      FList.LoadFromFile(AFileName);
      for var Cnt := 0 to FList.Count-1 do begin
        FData.SetData(FList[Cnt]);
        Self.FWindowDataList.Add(FData);;
      end;
    finally
      FList.Free;
    end;
  end;
end;

procedure TWindowManager.SaveToFile(AFileName: string);
begin
  var FList := TStringList.Create;
  try
    for var Cnt := 0 to Self.Count-1 do
      Self.FWindowDataList[Cnt].SaveToList(FList);
    FList.SaveToFile(AFileName);
  finally
    FList.Free;
  end;
end;

end.
