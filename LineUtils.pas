unit LineUtils;

// Pure helpers used by the script input splitter. Kept in a separate unit
// so they can be tested without opening a COM port.

interface

uses
  System.SysUtils;

type
  TScriptDelimiter = record
    Pos: Integer;  // 1-based position in the buffer
    Len: Integer;  // 2 for CRLF, 1 otherwise
  end;

function FindScriptDelimiter(const ABuffer: AnsiString): TScriptDelimiter;
function NextScriptLine(var ABuffer: AnsiString; out ALine: AnsiString): Boolean;

implementation

function FindScriptDelimiter(const ABuffer: AnsiString): TScriptDelimiter;
begin
  Result.Pos := 0;
  Result.Len := 1;

  // CRLF must be checked first: both characters belong to one delimiter.
  Result.Pos := Pos(AnsiString(#13#10), ABuffer);
  if Result.Pos > 0 then
  begin
    Result.Len := 2;
    Exit;
  end;

  Result.Pos := Pos(AnsiString(#10), ABuffer);
  if Result.Pos = 0 then Result.Pos := Pos(AnsiString(#13), ABuffer);
  if Result.Pos = 0 then Result.Pos := Pos(AnsiString(#4), ABuffer);
  if Result.Pos = 0 then Result.Pos := Pos(AnsiString(' '), ABuffer);
end;

function NextScriptLine(var ABuffer: AnsiString; out ALine: AnsiString): Boolean;
var
  D: TScriptDelimiter;
begin
  ALine := '';
  Result := False;
  if ABuffer = '' then Exit;

  D := FindScriptDelimiter(ABuffer);
  if D.Pos = 0 then Exit; // wait for the rest of the line

  ALine := Copy(ABuffer, 1, D.Pos - 1);
  Delete(ABuffer, 1, D.Pos + D.Len - 1);
  Result := True;
end;

end.
