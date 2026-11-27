program RunTests;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  LineUtils,
  COMPortsList,
  HexByteStr;

var
  Failures: Integer = 0;

procedure Check(const AName: string; ACondition: Boolean; const ADetail: string = '');
begin
  if ACondition then
    Writeln('PASS  ', AName)
  else
  begin
    Inc(Failures);
    Writeln('FAIL  ', AName, '  ', ADetail);
  end;
end;

function BytesEqual(const A, B: TBytes): Boolean;
var
  I: Integer;
begin
  Result := Length(A) = Length(B);
  if not Result then Exit;
  for I := 0 to High(A) do
    if A[I] <> B[I] then Exit(False);
end;

procedure TestPortNameParsing;
begin
  Writeln('--- Port names ---');
  Check('friendly name (COMx)',
    TComPortHelper.ExtractPortName('USB Serial Port (COM3)') = 'COM3');
  Check('bare comX, uppercased',
    TComPortHelper.ExtractPortName('com12 device') = 'COM12');
  Check('no COM token',
    TComPortHelper.ExtractPortName('CNCA1') = '');
  Check('device name without suffix',
    TComPortHelper.ExtractDeviceName('USB Serial Port (COM3)') = 'USB Serial Port');
  Check('trailing number COM10',
    TComPortHelper.TrailingNumber('COM10') = 10);
  Check('trailing number CNCA1',
    TComPortHelper.TrailingNumber('CNCA1') = 1);
  Check('no trailing number',
    TComPortHelper.TrailingNumber('COM0COM') = 0);
end;

procedure TestLineSplitting;
var
  Buf, Line: AnsiString;
begin
  Writeln('--- Script line splitting ---');

  Buf := 'A'#13#10'B';
  Check('CRLF first line', NextScriptLine(Buf, Line) and (Line = 'A'), string(Line));
  Check('CRLF remainder', Buf = 'B', string(Buf));

  Buf := 'A'#10'B';
  Check('LF', NextScriptLine(Buf, Line) and (Line = 'A') and (Buf = 'B'));

  Buf := 'A'#13'B';
  Check('CR', NextScriptLine(Buf, Line) and (Line = 'A') and (Buf = 'B'));

  Buf := 'A'#4'B';
  Check('EOT (#4)', NextScriptLine(Buf, Line) and (Line = 'A') and (Buf = 'B'));

  Buf := 'A B';
  Check('space', NextScriptLine(Buf, Line) and (Line = 'A') and (Buf = 'B'));

  Buf := 'A'#13#10'B'#13#10;
  Check('multiple lines 1', NextScriptLine(Buf, Line) and (Line = 'A'));
  Check('multiple lines 2', NextScriptLine(Buf, Line) and (Line = 'B'));
  Check('multiple lines end', (not NextScriptLine(Buf, Line)) and (Buf = ''));

  Buf := 'ABC';
  Check('no delimiter',
    (not NextScriptLine(Buf, Line)) and (Buf = 'ABC'));

  Buf := #13#10'A';
  Check('empty line is returned', NextScriptLine(Buf, Line) and
    (Line = '') and (Buf = 'A'));
end;

procedure TestHex;
var
  Expected, Actual: TBytes;
  Err: string;
begin
  Writeln('--- HEX conversion ---');
  Expected := TBytes.Create($DE, $AD, $BE, $EF);

  Actual := HexStrToArray('DE AD BE EF');
  Check('spaced HEX', BytesEqual(Expected, Actual));

  Actual := HexStrToArray('$DE$AD$BE$EF');
  Check('legacy $XX HEX', BytesEqual(Expected, Actual));

  Actual := HexStrToArray('123');
  Check('odd nibble ignored',
    BytesEqual(TBytes.Create($12), Actual));

  Check('bytes to HEX',
    BytesToHexStr(Expected).StartsWith('DE AD BE EF'));

  Check('0x prefix', TryParseHexBytes('0xDEADBEEF', Actual, Err) and
    BytesEqual(Expected, Actual), Err);
  Check('$ prefix', TryParseHexBytes('$DEADBEEF', Actual, Err) and
    BytesEqual(Expected, Actual), Err);
  Check('per-byte $XX', TryParseHexBytes('$DE$AD$BE$EF', Actual, Err) and
    BytesEqual(Expected, Actual), Err);
  Check('mixed separators', TryParseHexBytes('DE-AD:BE,EF', Actual, Err) and
    BytesEqual(Expected, Actual), Err);
  Check('odd digits rejected',
    not TryParseHexBytes('DEA', Actual, Err), Err);
  Check('invalid char rejected',
    not TryParseHexBytes('GG', Actual, Err), Err);

  Check('auto-detect 0x', LooksLikeHexInput('0xDEADBEEF'));
  Check('auto-detect $', LooksLikeHexInput('$DE$AD'));
  Check('auto-detect spaced', LooksLikeHexInput('DE AD BE EF'));
  Check('plain text stays text', not LooksLikeHexInput('DEADBEEF'));
  Check('normal command stays text', not LooksLikeHexInput('hello world'));
end;

begin
  TestPortNameParsing;
  TestLineSplitting;
  TestHex;
  Writeln;
  if Failures = 0 then
    Writeln('ALL TESTS PASSED')
  else
    Writeln(Failures, ' TEST(S) FAILED');
  ExitCode := Failures;
end.
