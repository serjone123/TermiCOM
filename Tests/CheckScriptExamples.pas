program CheckScriptExamples;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  ScriptExec;

type
  TCompileErrors = class
    procedure OnError(ACol, ALine: Cardinal; ErrMsg: string);
  end;

procedure TCompileErrors.OnError(ACol, ALine: Cardinal; ErrMsg: string);
begin
  Writeln('  line ', ALine, ', col ', ACol, ': ', ErrMsg);
end;

var
  Errors: TCompileErrors;
  Script: TSScript;
  Lines: TStringList;
  I: Integer;
begin
  Errors := TCompileErrors.Create;
  Script := TSScript.Create;
  try
    Script.OnCompileError := Errors.OnError;
    for I := 1 to ParamCount do
    begin
      Lines := TStringList.Create;
      try
        Lines.LoadFromFile(ParamStr(I));
        if Script.Compile(Lines.Text) then
          Writeln('OK    ', ParamStr(I))
        else
        begin
          Writeln('FAIL  ', ParamStr(I));
          ExitCode := 1;
        end;
      finally
        Lines.Free;
      end;
    end;
  finally
    Script.Free;
    Errors.Free;
  end;
end.
