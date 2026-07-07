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
const
  Digits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'
                                                            , 'a', 'b', 'c', 'd', 'e', 'f'];
implementation

function BytesToHexStr(const Bytes: TBytes): string;
var
  i, ln: Integer;

begin
  Result := '';
  ln:=0;
  for i := 0 to High(Bytes) do
    begin
      inc(ln);
      Result := Result + IntToHex(Bytes[i], 2) + ' ';
      if ln=8 then
        begin
          Result:=Result+': ';

        end;
      if ln> 15 then
        begin
          Result:=Result+sLineBreak;
          ln:=0;
        end;

    end;
  if Result <> '' then
    SetLength(Result, Length(Result) - 1); // убираем последний пробел
end;

function BytesToASCII(Bytes:TBytes; OutLength: integer = 0; NoPrintSym:TNoPrintSym=AsDot): string;
var
  strlen: integer;
begin
  strlen:=0;
  result:=  '';
  for var vByte in Bytes do
    begin
      if result='' then
        begin
          if vByte<32 then
          case NoPrintSym of
            AsIs:  result:= result + chr(vByte) ;
            AsDot: result:= result + '.'        ;
            AsHex: result:= result + vByte.ToHexString(2) ;
          end;
        end
      else
        begin
          inc (strlen);
          if (OutLength > 0) and (strlen = OutLength) then
            begin
              strlen:=0;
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
end;

function DigitFilter(AInput: string): string;
begin
  result:='';
  for var vChar in AInput do
    begin
      if vChar in Digits then result:= result + vChar ;

    end;
end;

function HexStrToArray(AHexStr: string): TBytes;
var
  i, vHexPos: Integer;
  sHexByte: string;
begin
  vHexPos:=0;
  var sInputStr :=  DigitFilter(AHexStr) ;
  var len:= (round(sInputStr.Length/2));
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
    //lbDataLen.Text:= Length(Result).ToString+ ' bytes';
end;

function StringToBytes(const S: string; Encoding: TEncoding = nil): TBytes;
begin
  if Encoding = nil then
    Encoding := TEncoding.ANSI; // или TEncoding.Default для системной кодировки

  Result := Encoding.GetBytes(S);
end;

end.
