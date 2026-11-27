unit CircularBuffer;

////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Модуль кольцевого буфера.                                                 //
//                                                                            //
//  Практически полностью написан нейросетью DeepSeek и вставлен в проект     //
//  TermiCOM, особо не разбираясь как оно там работает.                       //
//                                                                            //
//  Date:        23-Авг-2025
//  Date:        22-Июн-2026
//  Исправленная версия:                                                      //
//    - Добавлена потокобезопасность (TCriticalSection)                       //
//    - Введён указатель чтения FReadPosition и счётчик FCount                //
//    - Реализовано инкрементальное чтение (метод Read)                       //
//    - Исправлены ошибки работы с TStringStream (WriteBuffer/ReadBuffer)     //
//    - Корректная обработка переполнения буфера (сдвиг FReadPosition)        //
                                              //
//  Промпт писал: Асылгарев Сергей, serj.temp@mail.ru, @Serjone123            //
//                                                                            //
//  Copyright:   (c) 2025, Асылгарев Сергей                                   //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////

interface

uses
  SysUtils, Classes, Math, SyncObjs;

type
  TCircularBuffer = class
  private
    FStream: TStringStream;
    FBufferSize: Integer;
    FWritePosition: Integer;
    FReadPosition: Integer;          // указатель на начало непрочитанных данных
    FCount: Integer;                 // количество непрочитанных байт в буфере
    FBlockSize: Integer;
    FCriticalSection: TCriticalSection;

    procedure SetBufferSize(Value: Integer);
    procedure SetBlockSize(Value: Integer);
    function GetAvailableSpace: Integer;
    function GetAvailableBlocks: Integer;
    function GetCount: Integer;
  public
    constructor Create(BufferSize: Integer; BlockSize: Integer);
    destructor Destroy; override;

    // Запись данных
    procedure WriteData(const Data: array of Byte; DataLength: Integer); overload;
    procedure WriteData(const Data: string); overload;

    // Чтение данных с удалением из буфера (инкрементальное)
    function Read(var Buffer: TBytes; MaxBytes: Integer): Integer; overload;
    // Чтение с удалением, совместимость со старым интерфейсом
    function ReadData(var Data: array of Byte; var BytesRead: Integer): Boolean; overload;
    function ReadData(var Data: string; var BytesRead: Integer): Boolean; overload;

    // Чтение блока (целое число блоков)
    function ReadBlock(var Data: array of Byte): Boolean; overload;
    function ReadBlock(var Data: string): Boolean; overload;

    // Просмотр данных без удаления (Peek)
    function PeekData(StartPos: Integer; Length: Integer): string;

    // Получение всех непрочитанных данных без удаления
    function GetAsString: string;
    function GetAsBytes: TBytes;
    function GetAsHexStr: string;

    // Очистка буфера
    procedure Clear;

    // Свойства
    property BufferSize: Integer read FBufferSize write SetBufferSize;
    property BlockSize: Integer read FBlockSize write SetBlockSize;
    property Count: Integer read GetCount;
    property AvailableSpace: Integer read GetAvailableSpace;
    property AvailableBlocks: Integer read GetAvailableBlocks;
    property AsString: string read GetAsString;
    property AsBytes: TBytes read GetAsBytes;
  end;

var
  CB: TCircularBuffer;

implementation

{ TCircularBuffer }

constructor TCircularBuffer.Create(BufferSize: Integer; BlockSize: Integer);
begin
  inherited Create;
  FCriticalSection := TCriticalSection.Create;
  FStream := TStringStream.Create('', TEncoding.ANSI);
  SetBufferSize(BufferSize);
  SetBlockSize(BlockSize);
  FWritePosition := 0;
  FReadPosition := 0;
  FCount := 0;
end;

destructor TCircularBuffer.Destroy;
begin
  FCriticalSection.Free;
  FStream.Free;
  inherited Destroy;
end;

procedure TCircularBuffer.SetBufferSize(Value: Integer);
begin
  if Value <= 0 then
    raise Exception.Create('Buffer size must be greater than 0');

  FCriticalSection.Enter;
  try
    if FBufferSize <> Value then
    begin
      FBufferSize := Value;
      // Обрезаем поток до нового размера, если нужно
      if FStream.Size > FBufferSize then
      begin
        FStream.Size := FBufferSize;
        // Корректируем указатели, если они вышли за границы
        FWritePosition := FWritePosition mod FBufferSize;
        FReadPosition := FReadPosition mod FBufferSize;
        // Если FCount больше нового размера, то обрезаем
        if FCount > FBufferSize then
          FCount := FBufferSize;
      end;
      // Если новый размер меньше текущего количества данных, то теряем часть
      if FCount > FBufferSize then
      begin
        FReadPosition := (FWritePosition - FBufferSize + FBufferSize) mod FBufferSize;
        FCount := FBufferSize;
      end;
    end;
  finally
    FCriticalSection.Leave;
  end;
end;

procedure TCircularBuffer.SetBlockSize(Value: Integer);
begin
  if Value <= 0 then
    raise Exception.Create('Block size must be greater than 0');
  FBlockSize := Value;
end;

function TCircularBuffer.GetAvailableSpace: Integer;
begin
  FCriticalSection.Enter;
  try
    Result := FBufferSize - FCount;
  finally
    FCriticalSection.Leave;
  end;
end;

function TCircularBuffer.GetAvailableBlocks: Integer;
begin
  FCriticalSection.Enter;
  try
    if FBlockSize > 0 then
      Result := FCount div FBlockSize
    else
      Result := 0;
  finally
    FCriticalSection.Leave;
  end;
end;

function TCircularBuffer.GetCount: Integer;
begin
  FCriticalSection.Enter;
  try
    Result := FCount;
  finally
    FCriticalSection.Leave;
  end;
end;

procedure TCircularBuffer.WriteData(const Data: array of Byte; DataLength: Integer);
var
  BytesToWrite, FirstPart, SecondPart: Integer;
  Lost: Integer;
  TempBytes: TBytes;
begin
  if DataLength <= 0 then
    Exit;

  // Копируем входные данные во временный массив
  SetLength(TempBytes, DataLength);
  Move(Data[0], TempBytes[0], DataLength);

  FCriticalSection.Enter;
  try
    // Ограничиваем запись размером буфера
    BytesToWrite := Min(DataLength, FBufferSize);

    // Если записываем больше, чем свободно, то теряем старые данные
    if BytesToWrite > (FBufferSize - FCount) then
    begin
      Lost := BytesToWrite - (FBufferSize - FCount);
      // Сдвигаем указатель чтения на потерянные байты
      FReadPosition := (FReadPosition + Lost) mod FBufferSize;
      FCount := FBufferSize; // буфер полностью заполнен
    end;

    // Запись в поток
    if FWritePosition + BytesToWrite <= FBufferSize then
    begin
      // Всё помещается в конец
      FStream.Position := FWritePosition;
      FStream.WriteBuffer(TempBytes[0], BytesToWrite);
    end
    else
    begin
      // Разбиваем на две части
      FirstPart := FBufferSize - FWritePosition;
      SecondPart := BytesToWrite - FirstPart;

      FStream.Position := FWritePosition;
      FStream.WriteBuffer(TempBytes[0], FirstPart);

      FStream.Position := 0;
      FStream.WriteBuffer(TempBytes[FirstPart], SecondPart);
    end;

    // Обновляем указатель записи и счётчик
    FWritePosition := (FWritePosition + BytesToWrite) mod FBufferSize;
    if FCount + BytesToWrite > FBufferSize then
      FCount := FBufferSize
    else
      FCount := FCount + BytesToWrite;

  finally
    FCriticalSection.Leave;
  end;
end;

procedure TCircularBuffer.WriteData(const Data: string);
var
  Bytes: TBytes;
begin
  Bytes := TEncoding.ANSI.GetBytes(Data);
  WriteData(Bytes, Length(Bytes));
end;

function TCircularBuffer.Read(var Buffer: TBytes; MaxBytes: Integer): Integer;
var
  BytesToRead, FirstPart, SecondPart: Integer;
begin
  Result := 0;
  if MaxBytes <= 0 then Exit;

  FCriticalSection.Enter;
  try
    if FCount = 0 then Exit;

    BytesToRead := Min(MaxBytes, FCount);

    // Выделяем память в выходном буфере ОДИН раз (если он меньше нужного)
    if Length(Buffer) < BytesToRead then
      SetLength(Buffer, BytesToRead);

    // Чтение напрямую в Buffer без промежуточного TempBytes
    if FReadPosition + BytesToRead <= FBufferSize then
    begin
      FStream.Position := FReadPosition;
      FStream.ReadBuffer(Buffer[0], BytesToRead);
    end
    else
    begin
      FirstPart := FBufferSize - FReadPosition;
      SecondPart := BytesToRead - FirstPart;

      FStream.Position := FReadPosition;
      FStream.ReadBuffer(Buffer[0], FirstPart);

      FStream.Position := 0;
      FStream.ReadBuffer(Buffer[FirstPart], SecondPart);
    end;

    // Обновляем указатель чтения и счётчик
    FReadPosition := (FReadPosition + BytesToRead) mod FBufferSize;
    Dec(FCount, BytesToRead);

    Result := BytesToRead;
  finally
    FCriticalSection.Leave;
  end;
end;

// Совместимость со старым интерфейсом
function TCircularBuffer.ReadData(var Data: array of Byte; var BytesRead: Integer): Boolean;
var
  TempBytes: TBytes;
  MaxRead: Integer;
begin
  Result := False;
  BytesRead := 0;
  MaxRead := Length(Data);
  if MaxRead <= 0 then
    Exit;

  SetLength(TempBytes, MaxRead);
  BytesRead := Read(TempBytes, MaxRead);
  if BytesRead > 0 then
  begin
    Move(TempBytes[0], Data[0], BytesRead);
    Result := True;
  end;
end;

function TCircularBuffer.ReadData(var Data: string; var BytesRead: Integer): Boolean;
var
  TempBytes: TBytes;
  MaxRead: Integer;
begin
  Result := False;
  BytesRead := 0;
  MaxRead := Length(Data) * SizeOf(AnsiChar); // данные в буфере хранятся как ANSI-байты
  if MaxRead <= 0 then
    Exit;

  SetLength(TempBytes, MaxRead);
  BytesRead := Read(TempBytes, MaxRead);
  if BytesRead > 0 then
  begin
    Data := TEncoding.ANSI.GetString(TempBytes, 0, BytesRead);
    Result := True;
  end;
end;

function TCircularBuffer.ReadBlock(var Data: array of Byte): Boolean;
var
  BytesRead: Integer;
begin
  BytesRead := Min(Length(Data), FBlockSize);
  Result := ReadData(Data, BytesRead);
end;

function TCircularBuffer.ReadBlock(var Data: string): Boolean;
var
  TempData: TBytes;
begin
  SetLength(TempData, FBlockSize);
  Result := ReadBlock(TempData);
  if Result then
    Data := TEncoding.ANSI.GetString(TempData);
end;

// Просмотр данных без удаления (Peek)
function TCircularBuffer.PeekData(StartPos: Integer; Length: Integer): string;
var
  ActualStart, BytesToRead, FirstPart, SecondPart: Integer;
  TempBytes: TBytes;
begin
  Result := '';
  if Length <= 0 then
    Exit;

  FCriticalSection.Enter;
  try
    if FCount = 0 then
      Exit;

    // Корректируем начальную позицию относительно FReadPosition
    ActualStart := (FReadPosition + StartPos) mod FBufferSize;
    BytesToRead := Min(Length, FCount - StartPos);
    if BytesToRead <= 0 then
      Exit;

    SetLength(TempBytes, BytesToRead);

    if ActualStart + BytesToRead <= FBufferSize then
    begin
      FStream.Position := ActualStart;
      FStream.ReadBuffer(TempBytes[0], BytesToRead);
    end
    else
    begin
      FirstPart := FBufferSize - ActualStart;
      SecondPart := BytesToRead - FirstPart;

      FStream.Position := ActualStart;
      FStream.ReadBuffer(TempBytes[0], FirstPart);

      FStream.Position := 0;
      FStream.ReadBuffer(TempBytes[FirstPart], SecondPart);
    end;

    Result := TEncoding.ANSI.GetString(TempBytes);
  finally
    FCriticalSection.Leave;
  end;
end;

// Получение всех непрочитанных данных без удаления
function TCircularBuffer.GetAsString: string;
var
  TempBytes: TBytes;
begin
  FCriticalSection.Enter;
  try
    if FCount = 0 then
      Exit('');

    SetLength(TempBytes, FCount);
    // Используем тот же алгоритм, что и в Peek, но с StartPos=0 и Length=FCount
    // Можно использовать PeekData, но чтобы не дублировать, скопируем логику
    if FReadPosition + FCount <= FBufferSize then
    begin
      FStream.Position := FReadPosition;
      FStream.ReadBuffer(TempBytes[0], FCount);
    end
    else
    begin
      var FirstPart := FBufferSize - FReadPosition;
      var SecondPart := FCount - FirstPart;
      FStream.Position := FReadPosition;
      FStream.ReadBuffer(TempBytes[0], FirstPart);
      FStream.Position := 0;
      FStream.ReadBuffer(TempBytes[FirstPart], SecondPart);
    end;
    Result := TEncoding.ANSI.GetString(TempBytes);
  finally
    FCriticalSection.Leave;
  end;
end;

function TCircularBuffer.GetAsBytes: TBytes;
begin
  FCriticalSection.Enter;
  try
    if FCount = 0 then
      Exit(nil);

    SetLength(Result, FCount);
    if FReadPosition + FCount <= FBufferSize then
    begin
      FStream.Position := FReadPosition;
      FStream.ReadBuffer(Result[0], FCount);
    end
    else
    begin
      var FirstPart := FBufferSize - FReadPosition;
      var SecondPart := FCount - FirstPart;
      FStream.Position := FReadPosition;
      FStream.ReadBuffer(Result[0], FirstPart);
      FStream.Position := 0;
      FStream.ReadBuffer(Result[FirstPart], SecondPart);
    end;
  finally
    FCriticalSection.Leave;
  end;
end;

//function TCircularBuffer.GetAsHexStr: string;
//var
//  Bytes: TBytes;
//begin
//  Bytes := GetAsBytes;
//  Result := '';
//  for var bt in Bytes do
//    Result := Result + bt.ToHexString + ' ';
//end;
function TCircularBuffer.GetAsHexStr: string;
const
  HexDigits: array[0..15] of Char = '0123456789ABCDEF';
  ChunkSize = 4096; // Размер буфера для чтения (4 КБ - оптимально для кэша процессора)
var
  TotalBytes, BytesToRead, FirstPart, SecondPart: Integer;
  DestP: PChar;
  Chunk: array[0..ChunkSize - 1] of Byte;
  BytesInChunk, i, ProcessedBytes: Integer;
begin
  FCriticalSection.Enter;
  try
    TotalBytes := FCount;
    if TotalBytes = 0 then
      Exit('');

    // Выделяем память под строку ровно 1 раз
    // Длина = 2 hex-цифры на байт + пробел между байтами
    SetLength(Result, (TotalBytes * 3) - 1);
    DestP := PChar(Result);
    ProcessedBytes := 0;

    // Определяем объемы для двух частей циклического буфера
    if FReadPosition + TotalBytes <= FBufferSize then
    begin
      FirstPart := TotalBytes;
      SecondPart := 0;
    end
    else
    begin
      FirstPart := FBufferSize - FReadPosition;
      SecondPart := TotalBytes - FirstPart;
    end;

    // --- Шаг 1: Читаем и конвертируем ПЕРВУЮ часть буфера ---
    FStream.Position := FReadPosition;
    BytesToRead := FirstPart;
    while BytesToRead > 0 do
    begin
      BytesInChunk := ChunkSize;
      if BytesInChunk > BytesToRead then
        BytesInChunk := BytesToRead;

      FStream.ReadBuffer(Chunk[0], BytesInChunk);

      // Конвертируем прочитанную порцию на лету в указатель строки
      for i := 0 to BytesInChunk - 1 do
      begin
        DestP^ := HexDigits[Chunk[i] shr 4]; Inc(DestP);
        DestP^ := HexDigits[Chunk[i] and $0F]; Inc(DestP);
        Inc(ProcessedBytes);
        if ProcessedBytes < TotalBytes then
        begin
          DestP^ := ' '; Inc(DestP); // Пробел только между байтами
        end;
      end;

      Dec(BytesToRead, BytesInChunk);
    end;

    // --- Шаг 2: Читаем и конвертируем ВТОРУЮ часть буфера (если есть перенос) ---
    if SecondPart > 0 then
    begin
      FStream.Position := 0;
      BytesToRead := SecondPart;
      while BytesToRead > 0 do
      begin
        BytesInChunk := ChunkSize;
        if BytesInChunk > BytesToRead then
          BytesInChunk := BytesToRead;

        FStream.ReadBuffer(Chunk[0], BytesInChunk);

        for i := 0 to BytesInChunk - 1 do
        begin
          DestP^ := HexDigits[Chunk[i] shr 4]; Inc(DestP);
          DestP^ := HexDigits[Chunk[i] and $0F]; Inc(DestP);
          Inc(ProcessedBytes);
          if ProcessedBytes < TotalBytes then
          begin
            DestP^ := ' '; Inc(DestP);
          end;
        end;

        Dec(BytesToRead, BytesInChunk);
      end;
    end;

    // Записано ровно (TotalBytes * 3) - 1 символов: никакого лишнего
    // пробела и нулевого символа внутри строки нет.

  finally
    FCriticalSection.Leave;
  end;
end;

procedure TCircularBuffer.Clear;
begin
  FCriticalSection.Enter;
  try
    FStream.Size := 0;
    FStream.Size := FBufferSize;
    FWritePosition := 0;
    FReadPosition := 0;
    FCount := 0;
  finally
    FCriticalSection.Leave;
  end;
end;

end.
