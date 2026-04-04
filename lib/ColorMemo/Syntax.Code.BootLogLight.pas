unit Syntax.Code.BootLogLight;

interface

uses
  System.SysUtils, Syntax.Code, System.Generics.Collections, FMX.TextLayout,
  FMX.Graphics, System.UITypes, System.RegularExpressions;

type
  TCodeSyntaxBootLogLight = class(TCodeSyntax)
  private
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
  BootKeyWords : TArray<string> = ['U-Boot', 'U-BOOT', 'Linux', 'linux', 'kernel', 'booting', 'Boot', 'BOOT', 'Bootstrap',
    'SPI-NOR', 'DDR', 'Memory', 'Size', 'CPU', 'PLL', 'MHz', 'MHz,', 'freq:',
    'DRAM:', 'Flash:', 'Net:', 'USB', 'MTD', 'partitions', 'Initializing',
    'Register', 'Driver', 'probe', 'Create', 'Start', 'start', 'Init', 'init'
    , 'wifi', 'Wifi', 'WIFI', 'DHCP', 'TFTP', 'MMC', 'EMMC', 'SD', 'serial',
    'model', 'vendor', 'version', 'firmware', 'firmware_version', 'Mode', 'MODE'
    ];

  ErrKeyWords : TArray<string> = ['Error', 'ERROR', 'Failed', 'FAILED','failed', 'Timeout', 'TIMEOUT',
    'skip!', 'bug=', 'disable', 'Disabled', 'deregistering', 'not found', 'not',
    'taints', 'Suppressed', 'can''t', 'Can''t'];

  OKKeyWords : TArray<string> = ['done', 'OK', 'ok', 'success', 'SUCCESS', 'enabled', 'attached', 'finished',
    'chosen', 'obtained', 'adding', 'registered', 'Enabled', 'Start', 'ready',
    'ACCEPTED', 'accepted'];

  SysKeyWords : TArray<string> = ['GM8126', 'GM8128', 'Faraday', 'FTMAC110', 'FTDI210', 'FOTG200',
    'ISP', 'H.264', 'MPEG4', 'MJPEG', 'MP4', 'JPEG', 'RTC', 'I2C', 'I2S', 'PWM',
    'GPIO', 'ADC', 'DMA', 'EHCI', 'USB', 'SDHCI', 'Ralink', 'WiFi', 'eth0', 'eth1'] ;

  SpecKeyWords : TArray<string> = ['SPI_NOR', 'UBOOT', 'I2C', 'password', 'Password', 'PASSWORD'] ;

  WarningWords : TArray<string> = ['Warning', 'WARNING', 'Warn', 'WARN', 'alert', 'ALERT'];

  ImportantWords : TArray<string> = ['Important', 'CRITICAL', 'Critical', 'ATTENTION', 'Attention'];

implementation

{ TCodeSyntaxBootLogLight }

function TCodeSyntaxBootLogLight.IsPunctuation(const C: Char): Boolean;
begin
  Result := CharInSet(C, ['.', ',', ';', ':', '!', '?', ')', '(', '[', ']', '{', '}', '<', '>', '"', '''']);
end;

function TCodeSyntaxBootLogLight.CleanWord(const Word: string): string;
var
  I: Integer;
begin
  Result := Word;
  while (Length(Result) > 0) and IsPunctuation(Result[Length(Result)]) do
    SetLength(Result, Length(Result) - 1);
end;

constructor TCodeSyntaxBootLogLight.Create(DefaultFont: TFont; DefaultColor: TAlphaColor);
begin
  inherited;

  var KeyWord: TKeyWord;
  FKeyWords := TKeyWords.Create;

  // Ключевые слова загрузки - темно-синий
  KeyWord := TKeyWord.Create;
  KeyWord.Word := BootKeyWords;
  KeyWord.Color := $FF1E3A8A;  // темно-синий для светлого фона
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Специальные ключевые слова - темно-оранжевый
  KeyWord := TKeyWord.Create;
  KeyWord.Word := SpecKeyWords;
  KeyWord.Color := $FFC2410C;  // темно-оранжевый
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Ошибки - темно-красный
  KeyWord := TKeyWord.Create;
  KeyWord.Word := ErrKeyWords;
  KeyWord.Color := $FF991B1B;  // темно-красный
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Успешные операции - темно-зеленый
  KeyWord := TKeyWord.Create;
  KeyWord.Word := OKKeyWords;
  KeyWord.Color := $FF166534;  // темно-зеленый
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Системные компоненты - темно-фиолетовый
  KeyWord := TKeyWord.Create;
  KeyWord.Word := SysKeyWords;
  KeyWord.Color := $FF5B21B6;  // темно-фиолетовый
  KeyWord.Font.Assign(FDefaultFont);
  FKeyWords.Add(KeyWord);

  // Предупреждения - темно-оранжевый
  KeyWord := TKeyWord.Create;
  KeyWord.Word := WarningWords;
  KeyWord.Color := $FF92400E;  // темно-оранжевый
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  // Важные слова - черный жирный
  KeyWord := TKeyWord.Create;
  KeyWord.Word := ImportantWords;
  KeyWord.Color := $FF000000;  // черный
  KeyWord.Font.Assign(FDefaultFont);
  KeyWord.Font.Style := [TFontStyle.fsBold];
  FKeyWords.Add(KeyWord);

  FStringKey := TKeyWord.Create;
  FStringKey.Color := $FF854D0E;  // темно-желтый
  FStringKey.Font.Assign(FDefaultFont);

  FNumKey := TKeyWord.Create;
  FNumKey.Color := $FF6D28D9;  // фиолетовый
  FNumKey.Font.Assign(FDefaultFont);

  FCommentKey := TKeyWord.Create;
  FCommentKey.Color := $FF0369A1;  // синий
  FCommentKey.Font.Assign(FDefaultFont);

  FErrorKey := TKeyWord.Create;
  FErrorKey.Color := $FFDC2626;  // красный
  FErrorKey.Font.Assign(FDefaultFont);

  FSuccessKey := TKeyWord.Create;
  FSuccessKey.Color := $FF16A34A;  // зеленый
  FSuccessKey.Font.Assign(FDefaultFont);

  FAddressKey := TKeyWord.Create;
  FAddressKey.Color := $FFC026D3;  // фиолетовый для светлого фона
  FAddressKey.Font.Assign(FDefaultFont);
  FAddressKey.Font.Style := [TFontStyle.fsBold];

  FHexKey := TKeyWord.Create;
  FHexKey.Color := $FF0E7490;  // темно-голубой
  FHexKey.Font.Assign(FDefaultFont);

  FIPKey := TKeyWord.Create;
  FIPKey.Color := $FFC026D3;  // фиолетовый
  FIPKey.Font.Assign(FDefaultFont);
  FIPKey.Font.Style := [TFontStyle.fsBold];

  FMemoryKey := TKeyWord.Create;
  FMemoryKey.Color := $FFBE185D;  // темно-розовый
  FMemoryKey.Font.Assign(FDefaultFont);

  FWarningKey := TKeyWord.Create;
  FWarningKey.Color := $FFCA8A04;  // желтый для светлого фона
  FWarningKey.Font.Assign(FDefaultFont);
  FWarningKey.Font.Style := [TFontStyle.fsBold];

  FPathKey := TKeyWord.Create;
  FPathKey.Color := $FF0D9488;  // бирюзовый
  FPathKey.Font.Assign(FDefaultFont);

  FTimeKey := TKeyWord.Create;
  FTimeKey.Color := $FFEA580C;  // оранжевый
  FTimeKey.Font.Assign(FDefaultFont);
end;

destructor TCodeSyntaxBootLogLight.Destroy;
begin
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

function TCodeSyntaxBootLogLight.GetAttributesForLine(const Line: string; const Index: Integer): TArray<TTextAttributedRangeData>;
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
        if TRegEx.IsMatch(TimeStr, '^\[\s*\d+\.\d+\]$') or  // [    0.000000]
           TRegEx.IsMatch(TimeStr, '^\[\d{2}:\d{2}:\d{2}\]$') or  // [03:00:27]
           TRegEx.IsMatch(TimeStr, '^\[\d{2}\s\d{2}:\d{2}:\d{2}\]$') or  // [01 00:00:04]
           TRegEx.IsMatch(TimeStr, '^\[\d{2}-\d{2}\s\d{2}:\d{2}:\d{2}\]$') then  // [01-01 00:00:07]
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

        if TRegEx.IsMatch(TempBuf, '\b(?:\d{1,3}\.){3}\d{1,3}(?::\d+)?\b') then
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

        if TRegEx.IsMatch(TempBuf, '^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$') then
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
      if (C < Line.Length) and (Line.Chars[C] in ['/', '\', 'h', 'H', 'f', 'F']) then
      begin
        var PathStart := C;
        var PathEnd := C;
        var TempBuf := '';

        while (PathEnd < Line.Length) and
              (CharInSet(Line.Chars[PathEnd],
                ['a'..'z', 'A'..'Z', '0'..'9', '/', '\', ':', '.', '-', '_', '?', '=', '&', '%', '#', '@', '~', '+'])) do
        begin
          TempBuf := TempBuf + Line.Chars[PathEnd];
          Inc(PathEnd);
        end;

        if TRegEx.IsMatch(TempBuf, '^(https?|ftp)://') or
           TRegEx.IsMatch(TempBuf, '^[a-zA-Z]:\\.*') or
           TRegEx.IsMatch(TempBuf, '^/.*') or
           TRegEx.IsMatch(TempBuf, '^\./.*') or
           TRegEx.IsMatch(TempBuf, '^\.\./.*') then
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
          else if TRegEx.IsMatch(CleanBuf, '^[0-9a-fA-F]{4,}$') then
          begin
            Result := Result + [TTextAttributedRangeData.Create(
              TTextRange.Create(C - Buf.Length, Buf.Length),
              TTextAttribute.Create(FHexKey.Font, FHexKey.Color)
            )];
          end
          // Ключевые слова (без учета регистра)
          else if FKeyWords.FindWord(CleanBuf.ToUpper, KeyWord) then
          begin
            Result := Result + [TTextAttributedRangeData.Create(
              TTextRange.Create(C - Buf.Length, Buf.Length),
              TTextAttribute.Create(KeyWord.Font, KeyWord.Color)
            )];
          end
          // Размеры памяти
          else if (CleanBuf.Contains('MB') or CleanBuf.Contains('KB') or
                   CleanBuf.Contains('GB') or CleanBuf.Contains('Bytes') or
                   CleanBuf.Contains('kB') or CleanBuf.Contains('Kb')) then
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
  TCodeSyntax.RegisterSyntax(['bootloglight', 'dmesg', 'syslog', 'kernelog'], TCodeSyntaxBootLogLight);

end.
