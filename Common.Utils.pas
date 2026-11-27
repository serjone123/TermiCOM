unit Common.Utils;

interface
Uses System.SysUtils
   , System.Math
   , Winapi.Windows // GetVolumeInformation
   , System.Classes // TStringList
   , System.UITypes // TAlphaColorRec
   ;
function FileVersion(AFileName: string): string;

implementation

function FileVersion(AFileName: string): string;
const
  DefaultLangCode = '040904E4'; // English (US), Unicode
var
  szName: array[0..255] of Char;
  P: Pointer;
  Value: Pointer;
  Len: UINT;
  LangCode: string;
  LangID: LongWord;
  FSize: DWORD;
  FHandle: DWORD;
  FBuffer: Pointer;
begin
  Result := '';
  FBuffer := nil;
  FSize := 0;
  FHandle := 0;
  try
    try
      if AFileName = '' then
        Exit;
      FSize := GetFileVersionInfoSize(PChar(AFileName), FHandle);
      if FSize = 0 then
        Exit;

      GetMem(FBuffer, FSize);
      if not GetFileVersionInfo(PChar(AFileName), FHandle, FSize, FBuffer) then
        Exit;

      LangCode := DefaultLangCode;
      P := nil;
      Len := 0;
      if VerQueryValue(FBuffer, '\VarFileInfo\Translation', P, Len) and
         (P <> nil) and (Len >= SizeOf(LongWord)) then
      begin
        LangID := PLongWord(P)^;
        LangCode := IntToHex(MakeLong(HiWord(LangID), LoWord(LangID)), 8);
      end;

      StrPCopy(szName, '\StringFileInfo\' + LangCode + '\FileVersion');
      Value := nil;
      Len := 0;
      if VerQueryValue(FBuffer, szName, Value, Len) and (Value <> nil) and
         (Len > 0) then
        Result := StrPas(PChar(Value));
    except
      Result := '';
    end;
  finally
    if FBuffer <> nil then
      FreeMem(FBuffer, FSize);
  end;
end;
end.
