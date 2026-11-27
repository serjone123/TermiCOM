unit Syntax.Code.BootLogDark;

interface

uses
  System.SysUtils, Syntax.Code, System.Generics.Collections, FMX.TextLayout,
  FMX.Graphics, System.UITypes, System.RegularExpressions;

type
  TCodeSyntaxBootLog = class(TCodeSyntax)
  private
    FReTimeKernel: TRegEx;
    FReTimeHMSShort: TRegEx;
    FReTimeHMSDay: TRegEx;
    FReTimeHMSDate: TRegEx;
    FReIP: TRegEx;
    FReMAC: TRegEx;
    FReUrl: TRegEx;
    FReWinPath: TRegEx;
    FReUnixPath: TRegEx;
    FReUnixPath1: TRegEx;
    FReParentPath: TRegEx;
    FKeyWords: TKeyWords;
    FStringKey, FNumKey, FCommentKey, FErrorKey, FSuccessKey, FAddressKey: TKeyWord;
    FHexKey, FIPKey, FMemoryKey, FWarningKey, FPathKey, FTimeKey: TKeyWord;
    function IsPunctuation(const C: Char): Boolean;
    function CleanWord(const Word: string): string;
  public
    constructor Create(DefaultFont: TFont; DefaultColor: TAlphaColor); override;
    destructor Destroy; override;
    function GetAttributesForLine(const Line: string; const Index: Integer): TArray<TTextAttributedRangeData>; override;
  end;

var
  BootKeyWords : TArray<string> = ['u-boot', 'linux', 'kernel', 'booting', 'boot', 'bootstrap',
    'spi-nor', 'ddr', 'memory', 'size', 'cpu', 'pll', 'mhz', 'freq:',
    'dram:', 'flash:', 'net:', 'usb', 'mtd', 'partitions', 'initializing',
    'register', 'driver', 'probe', 'create', 'start', 'init'
    , 'dhcp', 'tftp', 'mmc', 'emmc', 'sd', 'serial',
    'model', 'vendor', 'version', 'firmware', 'firmware_version', 'mode'
    ];
                                //
  ErrKeyWords : TArray<string> = ['error', 'failed', 'timeout',
    'skip!', 'bug=', 'disable', 'deregistering', 'not found', 'not',
    'taints', 'suppressed', 'can''t', 'can''t'];

  OKKeyWords : TArray<string> = ['done', 'ok', 'success', 'enabled', 'attached', 'finished',
    'chosen', 'obtained', 'adding', 'registered', 'ready',
     'accepted'];

  SysKeyWords : TArray<string> = ['gm8126', 'gm8128', 'faraday', 'ftmac110', 'ftdi210', 'fotg200',
    'isp', 'h.264', 'mpeg4', 'mjpeg', 'mp4', 'jpeg', 'rtc', 'i2c', 'i2s', 'pwm',
    'gpio', 'adc', 'dma', 'ehci', 'sdhci', 'ralink', 'wifi', 'eth0', 'eth1'] ;

  SpecKeyWords : TArray<string> = ['spi_nor', 'uboot', 'password'] ;

  WarningWords : TArray<string> = ['warning', 'warn', 'alert'];

  WhiteBoldWords : TArray<string> = ['important', 'critical', 'attention'];

implementation

{ TCodeSyntaxBootLog }

function TCodeSyntaxBootLog.IsPunctuation(const C: Char): Boolean;
begin
  Result := CharInSet(C, ['.', ',', ';', ':', '!', '?', ')', '(', '[', ']', '{', '}', '<', '>', '"', '''']);
end;

function TCodeSyntaxBootLog.CleanWord(const Word: string): string;
begin
  Result := Word;
  // Удаляем пунктуацию в конце слова
  while (Length(Result) > 0) and IsPunctuation(Result[Length(Result)]) do
    SetLength(Result, Length(Result) - 1);
end;

constructor TCodeSyntaxBootLog.Create(DefaultFont: TFont; DefaultColor: TAlphaColor);
begin
  inherited;

  var KeyWord: TKeyWord;
  FKeyWords := TKeyWords.Create;

//   Ключевые слова загрузки
  KeyWord := TKeyWord.Create;
  KeyWord.Word := BootKeyWords;
  KeyWord.Color := $FF638FCF;  // синий
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Ключевые слова специальные
  KeyWord := TKeyWord.Create;
  KeyWord.Word := SpecKeyWords;
  KeyWord.Color := $FFFFFFCF;  // светло-желтый
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Ошибки
  KeyWord := TKeyWord.Create;
  KeyWord.Word := ErrKeyWords;
  KeyWord.Color := $FFF47067;  // красный
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Успешные операции
  KeyWord := TKeyWord.Create;
  KeyWord.Word := OKKeyWords;
  KeyWord.Color := $FF88E775;  // зеленый
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Системные компоненты
  KeyWord := TKeyWord.Create;
  KeyWord.Word := SysKeyWords;
  KeyWord.Color := $FFDCBDFB;  // фиолетовый
  KeyWord.Font.Assign(FDefaultFont);
  FKeyWords.Add(KeyWord);

  // Предупреждения
  KeyWord := TKeyWord.Create;
  KeyWord.Word := WarningWords;
  KeyWord.Color := $FF00FFFF;  // желтый
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Белые жирные слова
  KeyWord := TKeyWord.Create;
  KeyWord.Word := WhiteBoldWords;
  KeyWord.Color := $FFFFFFFF;  // белый
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  FStringKey := TKeyWord.Create;
  FStringKey.Color := $FFE7DB74;  // желтый
  FStringKey.Font.Assign(FDefaultFont);

  FNumKey := TKeyWord.Create;
  FNumKey.Color := $FFAC80FF;  // фиолетовый светлый
  FNumKey.Font.Assign(FDefaultFont);

  FCommentKey := TKeyWord.Create;
  FCommentKey.Color := $FF46A9FF;  // синий светлый
  FCommentKey.Font.Assign(FDefaultFont);

  FErrorKey := TKeyWord.Create;
  FErrorKey.Color := $FFFF0000;  // ярко-красный
  FErrorKey.Font.Assign(FDefaultFont);

  FSuccessKey := TKeyWord.Create;
  FSuccessKey.Color := $FF00FF00;  // ярко-зеленый
  FSuccessKey.Font.Assign(FDefaultFont);

  FAddressKey := TKeyWord.Create;
  FAddressKey.Color := $FFFF00FF;  // яркий розовый для черного фона
  FAddressKey.Font.Assign(FDefaultFont);
  FAddressKey.Font.Style := [TFontStyle.fsBold];

  FHexKey := TKeyWord.Create;
  FHexKey.Color := $FF87D0FF;  // голубой
  FHexKey.Font.Assign(FDefaultFont);

  FIPKey := TKeyWord.Create;
  FIPKey.Color := $FFFF00FF;  // яркий розовый
  FIPKey.Font.Assign(FDefaultFont);
  FIPKey.Font.Style := [TFontStyle.fsBold];

  FMemoryKey := TKeyWord.Create;
  FMemoryKey.Color := $FFFF7F85;  // розовый
  FMemoryKey.Font.Assign(FDefaultFont);

  FWarningKey := TKeyWord.Create;
  FWarningKey.Color := $FF00FFFF;  // желтый для предупреждений
  FWarningKey.Font.Assign(FDefaultFont);
  FWarningKey.Font.Style := [TFontStyle.fsBold];

  FPathKey := TKeyWord.Create;
  FPathKey.Color := $FF4ECDC4;  // бирюзовый
  FPathKey.Font.Assign(FDefaultFont);

  FTimeKey := TKeyWord.Create;
  FTimeKey.Color := $FFFFB347;  // оранжевый
  FTimeKey.Font.Assign(FDefaultFont);

  FReTimeKernel := TRegEx.Create('^\[\s*\d+\.\d+\]$', [roCompiled]);
  FReTimeHMSShort := TRegEx.Create('^\[\d{2}:\d{2}:\d{2}\]$', [roCompiled]);
  FReTimeHMSDay := TRegEx.Create('^\[\d{2}\s\d{2}:\d{2}:\d{2}\]$', [roCompiled]);
  FReTimeHMSDate := TRegEx.Create('^\[\d{2}-\d{2}\s\d{2}:\d{2}:\d{2}\]$', [roCompiled]);
  FReIP := TRegEx.Create('\b(?:\d{1,3}\.){3}\d{1,3}(?::\d+)?\b', [roCompiled]);
  FReMAC := TRegEx.Create('^(?:[0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}$', [roCompiled]);
  FReUrl := TRegEx.Create('^(https?|ftp)://', [roCompiled]);
  FReWinPath := TRegEx.Create('^[a-zA-Z]:\\.*', [roCompiled]);  // Windows путь
  FReUnixPath := TRegEx.Create('^/.*', [roCompiled]);  // Unix путь
  FReUnixPath1 := TRegEx.Create('^\./.*', [roCompiled]);  // Относительный Unix путь
  FReParentPath := TRegEx.Create('^\.\./.*', [roCompiled]);  // Относительный Unix путь
end;

destructor TCodeSyntaxBootLog.Destroy;
begin
  // TRegEx is a managed record: its compiled pattern is released automatically
  // when the object is destroyed; no explicit Free is available or needed.
  FStringKey.Free;
  FNumKey.Free;
  FCommentKey.Free;
  FErrorKey.Free;
  FSuccessKey.Free;
  FAddressKey.Free;
  FHexKey.Free;
  FIPKey.Free;
  FMemoryKey.Free;
  FWarningKey.Free;
  FPathKey.Free;
  FTimeKey.Free;
  FKeyWords.Free;
  inherited;
end;

function IsUrlPrefix(const Line: string; C: Integer): Boolean;
begin
  // Check the scheme at the current token position, not only at line start.
  Result :=
    ((C + 7 <= Line.Length) and (Line.Substring(C, 7) = 'http://')) or
    ((C + 8 <= Line.Length) and (Line.Substring(C, 8) = 'https://')) or
    ((C + 6 <= Line.Length) and (Line.Substring(C, 6) = 'ftp://'));
end;

function IsWindowsPathPrefix(const Line: string; C: Integer): Boolean;
begin
  Result :=
    (C + 2 < Line.Length) and
    CharInSet(Line.Chars[C], ['a'..'z', 'A'..'Z']) and
    (Line.Chars[C + 1] = ':') and
    (Line.Chars[C + 2] = '\');
end;

function IsHexWord(const S: string): Boolean;
var
  I: Integer;
  HasDigit: Boolean;
begin
  Result := False;

  // Bare hex must be unambiguous: at least 4 hex characters and at least one
  // digit, so ordinary words like 'bad', 'face' or 'dead' stay plain words.
  // Explicit 0x... values are handled by the dedicated branch above.
  if Length(S) < 4 then
    Exit;

  HasDigit := False;
  for I := 1 to Length(S) do
  begin
    if CharInSet(S[I], ['0'..'9']) then
      HasDigit := True
    else if not CharInSet(S[I], ['a'..'f', 'A'..'F']) then
      Exit;
  end;

  Result := HasDigit;
end;

function TryParseMemorySize(const S: string): Boolean;
var
  NumPart: string;
  Value: Extended;
begin
  Result := False;

  if S.tolower.EndsWith('gb') then
    NumPart := S.Substring(0, S.Length - 2)
  else if S.tolower.EndsWith('mb') then
    NumPart := S.Substring(0, S.Length - 2)
  else if S.tolower.EndsWith('kb') then
    NumPart := S.Substring(0, S.Length - 2)
  else if S.tolower.EndsWith('bytes') then
    NumPart := S.Substring(0, S.Length - 5)
  else
    Exit;

  NumPart := Trim(NumPart);

  Result := TryStrToFloat(NumPart, Value);
end;

function TCodeSyntaxBootLog.GetAttributesForLine(const Line: string; const Index: Integer): TArray<TTextAttributedRangeData>;
const
  Seps = [' ', ';', ')', '(', '[', ']', ':', '<', '>', '+', '-', '=', '*', '/', '\', '{', '}', '"', ''''];
begin
  if FCached.TryGetValue(Index, Result) then
    Exit;

  try
    var Buf: string := '';

    // Обработка комментариев (строки, начинающиеся с # или =)
    if (Line.StartsWith('#')) or (Line.StartsWith('=')) then
    begin
      Result := Result + [
        TTextAttributedRangeData.Create(
          TTextRange.Create(0, Line.Length),
          TTextAttribute.Create(FCommentKey.Font, FCommentKey.Color)
        )];
      Exit;
    end;

    var C := 0;
    while C <= Line.Length do
    begin
      if Line.IsEmpty then
        Break;

      // Обработка временных меток [00:00:00], [01-01 00:00:00], [    0.000000]
      if (C < Line.Length) and (Line.Chars[C] = '[') then
      begin
        var TimeStart := C;
        var TimeEnd := C + 1;
        while (TimeEnd < Line.Length) and (Line.Chars[TimeEnd] <> ']') do
          Inc(TimeEnd);
        if TimeEnd < Line.Length then
          Inc(TimeEnd); // Включаем закрывающую скобку

        var TimeStr := Line.Substring(TimeStart, TimeEnd - TimeStart);
        if
           FReTimeKernel.IsMatch(TimeStr) or
           FReTimeHMSShort.IsMatch(TimeStr) or
           FReTimeHMSDay.IsMatch(TimeStr) or
           FReTimeHMSDate.IsMatch(TimeStr)
//           TRegEx.IsMatch(TimeStr, '^\[\s*\d+\.\d+\]$') or  // [    0.000000]
//           TRegEx.IsMatch(TimeStr, '^\[\d{2}:\d{2}:\d{2}\]$') or  // [03:00:27]
//           TRegEx.IsMatch(TimeStr, '^\[\d{2}\s\d{2}:\d{2}:\d{2}\]$') or  // [01 00:00:04]
//           TRegEx.IsMatch(TimeStr, '^\[\d{2}-\d{2}\s\d{2}:\d{2}:\d{2}\]$') // [01-01 00:00:07]
           then
        begin
          Result := Result + [
            TTextAttributedRangeData.Create(
              TTextRange.Create(TimeStart, TimeEnd - TimeStart),
              TTextAttribute.Create(FTimeKey.Font, FTimeKey.Color)
            )];
          C := TimeEnd;
          Buf := '';
          Continue;
        end;
      end;

      // Обработка HEX-адресов (0x...)
      if (C < Line.Length - 1) and (Line.Chars[C] = '0') and (Line.Chars[C + 1] = 'x') then
      begin
        var HexStart := C;
        var HexEnd := C + 2;
        while (HexEnd < Line.Length) and (CharInSet(Line.Chars[HexEnd], ['0'..'9', 'a'..'f', 'A'..'F'])) do
          Inc(HexEnd);

        Result := Result + [
          TTextAttributedRangeData.Create(
            TTextRange.Create(HexStart, HexEnd - HexStart),
            TTextAttribute.Create(FHexKey.Font, FHexKey.Color)
          )];
        C := HexEnd;
        Buf := '';
        Continue;
      end;

      // Обработка IP-адресов с портами
      if (C < Line.Length) and (CharInSet(Line.Chars[C], ['0'..'9'])) then
      begin
        var IPStart := C;
        var IPEnd := C;
        var TempBuf := '';
        while (IPEnd < Line.Length) and (CharInSet(Line.Chars[IPEnd], ['0'..'9', '.', ':'])) do
        begin
          TempBuf := TempBuf + Line.Chars[IPEnd];
          Inc(IPEnd);
        end;

//        if TRegEx.IsMatch(TempBuf, '\b(?:\d{1,3}\.){3}\d{1,3}(?::\d+)?\b') then
        if FReIP.IsMatch(TempBuf) then
        begin
          Result := Result + [
            TTextAttributedRangeData.Create(
              TTextRange.Create(IPStart, IPEnd - IPStart),
              TTextAttribute.Create(FIPKey.Font, FIPKey.Color)
            )];
          C := IPEnd;
          Buf := '';
          Continue;
        end;
      end;

      // Обработка MAC-адресов (формат 00:30:1B:BA:02:DB или 00-30-1B-BA-02-DB)
      if (C < Line.Length) and (CharInSet(Line.Chars[C], ['0'..'9', 'a'..'f', 'A'..'F'])) then
      begin
        var MACStart := C;
        var MACEnd := C;
        var TempBuf := '';
        while (MACEnd < Line.Length) and (CharInSet(Line.Chars[MACEnd], ['0'..'9', 'a'..'f', 'A'..'F', ':', '-'])) do
        begin
          TempBuf := TempBuf + Line.Chars[MACEnd];
          Inc(MACEnd);
        end;

//        if TRegEx.IsMatch(TempBuf, '^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$') then
        if FReMAC.IsMatch(TempBuf) then
        begin
          Result := Result + [
            TTextAttributedRangeData.Create(
              TTextRange.Create(MACStart, MACEnd - MACStart),
              TTextAttribute.Create(FAddressKey.Font, FAddressKey.Color)
            )];
          C := MACEnd;
          Buf := '';
          Continue;
        end;
      end;

      // Обработка путей и ссылок
//      if (C < Line.Length) and (Line.Chars[C] in ['/', '\', 'h', 'H', 'f', 'F']) then
      if (C < Line.Length) and
         ((Line.Chars[C] = '/') or
          (Line.Chars[C] = '\') or
          IsUrlPrefix(Line, C) or
          IsWindowsPathPrefix(Line, C)) then
      begin
        var PathStart := C;
        var PathEnd := C;
        var TempBuf := '';

        // Проверяем, может ли это быть URL
        while (PathEnd < Line.Length) and
              (CharInSet(Line.Chars[PathEnd],
                ['a'..'z', 'A'..'Z', '0'..'9', '/', '\', ':', '.', '-', '_', '?', '=', '&', '%', '#', '@', '~', '+'])) do
        begin
          TempBuf := TempBuf + Line.Chars[PathEnd];
          Inc(PathEnd);
        end;

        // Проверка на URL
        if FReUrl.IsMatch(TempBuf) or
           FReWinPath.IsMatch(TempBuf) or  // Windows путь
           FReUnixPath.IsMatch(TempBuf) or  // Unix путь
           FReUnixPath1.IsMatch(TempBuf) or  // Относительный Unix путь
           FReParentPath.IsMatch(TempBuf) then  // Родительский каталог
        begin
          Result := Result + [
            TTextAttributedRangeData.Create(
              TTextRange.Create(PathStart, PathEnd - PathStart),
              TTextAttribute.Create(FPathKey.Font, FPathKey.Color)
            )];
          C := PathEnd;
          Buf := '';
          Continue;
        end;
      end;

      if (C = Line.Length) or CharInSet(Line.Chars[C], Seps) then
      begin
        if not Buf.IsEmpty then
        begin
          var KeyWord: TKeyWord;
          var FL: Extended;
          var CleanBuf := CleanWord(Buf);

          // Числа
          if TryStrToFloat(CleanBuf.Replace('.', FormatSettings.DecimalSeparator), FL) then
          begin
            Result := Result + [TTextAttributedRangeData.Create(
              TTextRange.Create(C - Buf.Length, Buf.Length),
              TTextAttribute.Create(FNumKey.Font, FNumKey.Color)
            )];
          end
          // HEX-значения (без 0x)
//          else if TRegEx.IsMatch(CleanBuf, '^[0-9a-fA-F]{4,}$') then
          else if IsHexWord(CleanBuf) then
          begin
            Result := Result + [TTextAttributedRangeData.Create(
              TTextRange.Create(C - Buf.Length, Buf.Length),
              TTextAttribute.Create(FHexKey.Font, FHexKey.Color)
            )];
          end
          // Ключевые слова (без учета регистра)
          else if FKeyWords.FindWord(CleanBuf, KeyWord) then
          begin
            Result := Result + [TTextAttributedRangeData.Create(
              TTextRange.Create(C - Buf.Length, Buf.Length),
              TTextAttribute.Create(KeyWord.Font, KeyWord.Color)
            )];
          end
          // Размеры памяти
//          else if (CleanBuf.Contains('MB') or CleanBuf.Contains('KB') or
//                   CleanBuf.Contains('GB') or CleanBuf.Contains('Bytes') or
//                   CleanBuf.Contains('kB') or CleanBuf.Contains('Kb')) then
          else if (TryParseMemorySize(CleanBuf)) then
          begin
            var NumPart := CleanBuf;
            var TestValue: Extended;
            if TryStrToFloat(NumPart.Replace('MB', '').Replace('KB', '').Replace('GB', '')
                             .Replace('Bytes', '').Replace('kB', '').Replace('Kb', '')
                             .Replace(' ', ''), TestValue) then
            begin
              Result := Result + [TTextAttributedRangeData.Create(
                TTextRange.Create(C - Buf.Length, Buf.Length),
                TTextAttribute.Create(FMemoryKey.Font, FMemoryKey.Color)
              )];
            end;
          end;

          Buf := '';
        end;
      end
      else
        Buf := Buf + Line.Chars[C];

      Inc(C);
    end;

  finally
    FCached.AddOrSetValue(Index, Result);
  end;
end;

initialization
  TCodeSyntax.RegisterSyntax(['bootlogdark', 'dmesg', 'syslog', 'kernelog'], TCodeSyntaxBootLog);

end.
