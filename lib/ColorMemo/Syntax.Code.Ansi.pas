unit Syntax.Code.Ansi;

interface

uses
  System.SysUtils, System.Classes, System.Generics.Collections,
  System.UITypes, System.RegularExpressions,
  FMX.Graphics, FMX.TextLayout,
  Syntax.Code;

type
  TAnsiStyle = record
    Foreground: TAlphaColor;
    Background: TAlphaColor;
    Style: TFontStyles;
  end;

  TCodeSyntaxAnsi = class(TCodeSyntax)
  private
    FDefaultStyle: TAnsiStyle;
    function ParseAnsiCodes(const Codes: string; var Style: TAnsiStyle): Boolean;
    function MapColorCode(const Code: Integer; IsForeground: Boolean): TAlphaColor;
  public
    constructor Create(DefaultFont: TFont; DefaultColor: TAlphaColor); override;
    function GetAttributesForLine(const Line: string; const Index: Integer): TArray<TTextAttributedRangeData>; override;
  end;

implementation

uses
  System.Math, FMX.Types;

{ TCodeSyntaxAnsi }

constructor TCodeSyntaxAnsi.Create(DefaultFont: TFont; DefaultColor: TAlphaColor);
begin
  inherited;
  // Начальный стиль – белый текст на чёрном фоне (или наследуемый)
  FDefaultStyle.Foreground := DefaultColor;
  FDefaultStyle.Background := TAlphaColorRec.Black;
  FDefaultStyle.Style := [];
end;

function TCodeSyntaxAnsi.MapColorCode(const Code: Integer; IsForeground: Boolean): TAlphaColor;
const
  // Стандартные цвета ANSI (0..7)
  AnsiColors: array[0..7] of TAlphaColor = (
    TAlphaColorRec.Black,   // 0
    TAlphaColorRec.Red,     // 1
    TAlphaColorRec.Green,   // 2
    TAlphaColorRec.Yellow,  // 3
    TAlphaColorRec.Blue,    // 4
    TAlphaColorRec.Magenta, // 5
    TAlphaColorRec.Cyan,    // 6
    TAlphaColorRec.White    // 7
  );
  // Яркие версии (90..97, 100..107) – можно сделать светлее
  BrightAnsiColors: array[0..7] of TAlphaColor = (
    TAlphaColorRec.Darkgray, // 90
    TAlphaColorRec.Lightcoral,
    TAlphaColorRec.Lightgreen,
    TAlphaColorRec.Lightyellow,
    TAlphaColorRec.Lightblue,
    TAlphaColorRec.Lightpink,
    TAlphaColorRec.Lightcyan,
    TAlphaColorRec.White
  );
begin
  if IsForeground then
  begin
    if Code in [30..37] then
      Exit(AnsiColors[Code - 30])
    else if Code in [90..97] then
      Exit(BrightAnsiColors[Code - 90])
    else
      Exit(FDefaultStyle.Foreground);
  end
  else
  begin
    if Code in [40..47] then
      Exit(AnsiColors[Code - 40])
    else if Code in [100..107] then
      Exit(BrightAnsiColors[Code - 100])
    else
      Exit(FDefaultStyle.Background);
  end;
end;

function TCodeSyntaxAnsi.ParseAnsiCodes(const Codes: string; var Style: TAnsiStyle): Boolean;
var
  Parts: TArray<string>;
  S: string;
  Code: Integer;
begin
  Result := False;
  if Codes = '' then
    Exit;

  // Разделяем коды по ';'
  Parts := Codes.Split([';']);
  for S in Parts do
  begin
    if S = '' then
      Continue;

    Code := StrToIntDef(S, -1);
    if Code = -1 then
      Continue;

    Result := True;

    case Code of
      0: // Сброс
        begin
          Style := FDefaultStyle;
        end;
      1: Style.Style := Style.Style + [TFontStyle.fsBold];
      3: Style.Style := Style.Style + [TFontStyle.fsItalic];
      4: Style.Style := Style.Style + [TFontStyle.fsUnderline];
      22: Style.Style := Style.Style - [TFontStyle.fsBold];
      23: Style.Style := Style.Style - [TFontStyle.fsItalic];
      24: Style.Style := Style.Style - [TFontStyle.fsUnderline];
      30..37, 90..97:
        Style.Foreground := MapColorCode(Code, True);
      40..47, 100..107:
        Style.Background := MapColorCode(Code, False);
    end;
  end;
end;

function TCodeSyntaxAnsi.GetAttributesForLine(const Line: string; const Index: Integer): TArray<TTextAttributedRangeData>;
var
  CurrentStyle: TAnsiStyle;
  Pos: Integer;
  StartPos: Integer;
  EscPos: Integer;
  EndPos: Integer;
  Seq: string;
  Attr: TTextAttribute;
  SegText: string;
begin
  // Если есть кэш – используем
  if FCached.TryGetValue(Index, Result) then
    Exit;

  Result := [];
  CurrentStyle := FDefaultStyle;
  Pos := 1;

  while Pos <= Line.Length do
  begin
    // Ищем начало ESC-последовательности: #27 + '['
    EscPos := Pos;
    while (EscPos <= Line.Length) and (Line[EscPos] <> #27) do
      Inc(EscPos);

    // Если нашли ESC, то перед ним есть текст
    if EscPos > Pos then
    begin
      // Сегмент текста без управляющих символов
      SegText := Line.Substring(Pos - 1, EscPos - Pos);
      // Применяем текущий стиль
      Attr := TTextAttribute.Create(FDefaultFont, CurrentStyle.Foreground);
      Attr.Font.Style := CurrentStyle.Style;
      // Добавляем диапазон
      Result := Result + [
        TTextAttributedRangeData.Create(
          TTextRange.Create(Pos - 1, SegText.Length),
          Attr
        )
      ];
      Pos := EscPos;
    end;

    // Обрабатываем управляющую последовательность
    if (Pos <= Line.Length) and (Line[Pos] = #27) and (Pos + 1 <= Line.Length) and (Line[Pos + 1] = '[') then
    begin
      var EscAttr := TTextAttribute.Create(FDefaultFont, TAlphaColorRec.Null);
      EscAttr.Font.Size := 0;
      Result := Result + [
        TTextAttributedRangeData.Create(
          TTextRange.Create(StartPos, EndPos - StartPos + 1), // вся последовательность
          EscAttr
        )
];
      StartPos := Pos;
      EndPos := Pos + 2; // после '['
      while (EndPos <= Line.Length) and not CharInSet(Line[EndPos], ['a'..'z', 'A'..'Z']) do
        Inc(EndPos);
      if EndPos <= Line.Length then
      begin
        Seq := Line.Substring(StartPos + 2, EndPos - StartPos - 2);
        // Парсим коды и обновляем стиль
        ParseAnsiCodes(Seq, CurrentStyle);
        Pos := EndPos + 1; // пропускаем букву (m)
      end
      else
        Pos := EndPos; // если не нашли завершающую букву, выходим
    end
    else
      Break;
  end;

  // Если остался текст после последней последовательности
  if Pos <= Line.Length then
  begin
    SegText := Line.Substring(Pos - 1);
    Attr := TTextAttribute.Create(FDefaultFont, CurrentStyle.Foreground);
    Attr.Font.Style := CurrentStyle.Style;
    Result := Result + [
      TTextAttributedRangeData.Create(
        TTextRange.Create(Pos - 1, SegText.Length),
        Attr
      )
    ];
  end;

  // Сохраняем в кэш
  FCached.AddOrSetValue(Index, Result);
end;

initialization
  // Регистрируем синтаксис с именем 'ansi' (можно добавить и другие)
  TCodeSyntax.RegisterSyntax(['ansi', 'ansilog', 'terminal'], TCodeSyntaxAnsi);

end.
