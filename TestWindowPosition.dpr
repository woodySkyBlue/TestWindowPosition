program TestWindowPosition;

uses
  Vcl.Forms,
  Main in 'Main.pas' {FormMain},
  UnitWindowPosition in 'UnitWindowPosition.pas',
  SaveAppData in 'SaveAppData.pas' {FormSaveAppData};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormMain, FormMain);
  Application.CreateForm(TFormSaveAppData, FormSaveAppData);
  Application.Run;
end.
