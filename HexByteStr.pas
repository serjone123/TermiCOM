unit HexByteStr;

interface

uses
  System.SysUtils
  ;
type
  TNoPrintSym = (AsIs, AsDot, AsHex);

  function BytesToASCII(Bytes:TBytes; OutLength: integer = 0; NoPrintSym:TNoPrintSym=AsDot): string;
  function HexStrToArray(AHexStr: string):TBytes;
  function DigitFilter(AInput: string):string;
  function StringToBytes(const S: string; Encoding: TEncoding = nil): TBytes;
  function BytesToHexStr(const Bytes: TBytes): string;
  function LooksLikeHexInput(const AInput: string): Boolean;  function TryParseHexBytes(const AInput: string; out Bytes: TBytes;
    out AError: string): Boolean;
const
  Digits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'
                                                             , 'a', 'b', 'c', 'd', 'e', 'f'];

implementation

function BytesToHexStr(const Bytes: TBytes): string;
var
  i, ln: Integer;
  SB: TStringBuilder;
begin
  SB := TStringBuilder.Create;
  try
    ln := 0;
    for i := 0 to High(Bytes) do
      begin
        inc(ln);
        SB.Append(IntToHex(Bytes[i], 2));
        SB.Append(' ');
        if ln=8 then
          begin
            SB.Append(': ');
          end;
        if ln> 15 then
          begin
            SB.Append(sLineBreak);
            ln:=0;
          end;

      end;
    if SB.Length > 0 then
      SB.Length := SB.Length - 1; // drop trailing separator
    Result := SB.ToString;
  finally
    SB.Free;
  end;
end;

function BytesToASCII(Bytes:TBytes; OutLength: integer = 0; NoPrintSym:TNoPrintSym=AsDot): string;
var
  strlen: integer;
begin
  strlen:=0;
  result:=  '';
  for var vByte in Bytes do
    begin
      inc(strlen);
      if (OutLength > 0) and (strlen > OutLength) then
        begin
          strlen:=1;
          result:=result+sLineBreak;
        end;
      if vByte<32 then
        begin
          case NoPrintSym of
            AsIs:  result:= result + chr(vByte) ;
            AsDot: result:= result + '.'        ;
            AsHex: result:= result + '0x' + vByte.ToHexString(2) ;
          end;
        end else   result:= result + chr(vByte) ;
    end;
end;

function DigitFilter(AInput: string): string;
begin
  result:='';
  for var vChar in AInput do
    begin
      if CharInSet(vChar, Digits) then result:= result + vChar ;

    end;
end;

function HexStrToArray(AHexStr: string): TBytes;
var
  i, vHexPos: Integer;
  sHexByte: string;
begin
  vHexPos:=0;
  var sInputStr :=  DigitFilter(AHexStr) ;
  // reserve enough memory for pairs, then cut off unused tail for odd length
  var len:= ((sInputStr.Length + 1) div 2);
  SetLength(result, len);
  var HexLen:= sInputStr.Length ;
  for I := 1 to HexLen do
    begin
//      if sInputStr[i]=' ' then continue;

//      case sHexByte.Length of
//        0: sHexByte:= '$'+sInputStr[i];
//        1:
//          begin
//            sHexByte:= sHexByte+sInputStr[i];
//            //Memo1.Lines.Add(sHexByte)  ;
//            result[vHexPos]:= strtoint(sHexByte);
//            inc(vHexPos);
//            sHexByte:='';
//          end;
//      end;

      case I mod 2 of
        1: sHexByte:= '$'+sInputStr[i];
        0:
          begin
            sHexByte:= sHexByte+sInputStr[i];
            //Memo1.Lines.Add(sHexByte)  ;
            result[vHexPos]:= strtoint(sHexByte);
            inc(vHexPos);
          end;
      end;
    end;
  // odd trailing nibble is ignored; never transmit a phantom zero byte
  SetLength(Result, vHexPos);
  //lbDataLen.Text:= Length(Result).ToString+ ' bytes';
end;

function LooksLikeHexInput(const AInput: string): Boolean;
var
  S: string;
  I: Integer;
  HasSeparator: Boolean;
begin
  S := Trim(AInput);
  Result := False;
  if S = '' then Exit;

  if S.StartsWith('0x') or S.StartsWith('0X') or S.StartsWith('$') then
    Exit(True);

  HasSeparator := False;
  for I := 1 to Length(S) do
  begin
    if CharInSet(S[I], [' ', ',', ';', '-', ':', '$', 'x', 'X']) then
      HasSeparator := True
    else if not CharInSet(S[I], Digits) then
      Exit(False);
  end;
  // "DEADBEEF" без префикса может быть обычной текстовой командой.
  Result := HasSeparator;
end;
function TryParseHexBytes(const AInput: string; out Bytes: TBytes;
  out AError: string): Boolean;
var
  S, HexDigits: string;
  I: Integer;
  C: Char;
begin
  Bytes := nil;
  AError := '';
  Result := False;
  S := Trim(AInput);

  // Один префикс на всю строку: 0xDEADBEEF или $DEADBEEF.
  if S.StartsWith('0x') or S.StartsWith('0X') then
    Delete(S, 1, 2)
  else if S.StartsWith('$') then
    Delete(S, 1, 1);

  HexDigits := '';
  for I := 1 to Length(S) do
  begin
    C := S[I];
    if CharInSet(C, Digits) then
      HexDigits := HexDigits + C
    else if not CharInSet(C, [' ', ',', ';', '-', ':', '$', 'x', 'X']) then
    begin
      AError := 'недопустимый символ "' + C + '"';
      Exit;
    end;
  end;

  if HexDigits = '' then
  begin
    AError := 'нет HEX-цифр';
    Exit;
  end;
  if Odd(Length(HexDigits)) then
  begin
    AError := 'нечётное число HEX-цифр';
    Exit;
  end;

  SetLength(Bytes, Length(HexDigits) div 2);
  for I := 0 to High(Bytes) do
    Bytes[I] := StrToInt('$' + Copy(HexDigits, I * 2 + 1, 2));
  Result := True;
end;

function StringToBytes(const S: string; Encoding: TEncoding = nil): TBytes;
begin
  if Encoding = nil then
    Encoding := TEncoding.ANSI; // ��� TEncoding.Default ��� ��������� ���������

  Result := Encoding.GetBytes(S);
end;

end.
