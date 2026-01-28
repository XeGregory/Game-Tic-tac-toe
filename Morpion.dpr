program Morpion;

uses
  Vcl.Forms,
  UMorpion in 'UMorpion.pas' {FMorpion};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFMorpion, FMorpion);
  Application.Run;
end.
