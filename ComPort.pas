unit ComPort;

////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Class:       TComPort                                                     //
//                                                                            //
//  Description: Asynchronous (overlapped) COM port                           //
//  Version:     1.0                                                          //
//  Date:        10-Jun-2003                                                  //
//  Author:      Igor Pavlov, pavlov_igor@nm.ru                               //
//                                                                            //
//  Copyright:   (c) 2003, Igor Pavlov                                        //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////

////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//   Serjone: Когда-то давно брал модуль ком порта товарища выше              //
//            поэтому оставляю его копирайт, хоть код и претерпел             //
//            значительные изменения                                          //
//                                                                            //
//            Август 2025                                                     //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////
interface

uses
  SysUtils
  , Windows
  , Variants, Classes
, CircularBuffer
, System.Generics.Collections
, System.SyncObjs
, HexByteStr
, ScriptExec
  ;

type

  EComPortError = class(Exception);

  TBaudRate = (br110 = 110,
               br300 = 300,
               br600 = 600,
               br1200 = 1200,
               br2400 = 2400,
               br4800 = 4800,
               br9600 = 9600,
               br14400 = 14400,
               br19200 = 19200,
               br38400 = 38400,
               br56000 = 56000,
               br57600 = 57600,
               br115200 = $1C200,
               br128000 = $1F400,
               br256000 = $3E800);
//  TBaudRate = (br110 = CBR_110,
//               br300 = CBR_300,
//               br600 = CBR_600,
//               br1200 = CBR_1200,
//               br2400 = CBR_2400,
//               br4800 = CBR_4800,
//               br9600 = CBR_9600,
//               br14400 = CBR_14400,
//               br19200 = CBR_19200,
//               br38400 = CBR_38400,
//               br56000 = CBR_56000,
//               br57600 = CBR_57600,
//               br115200 = CBR_115200,
//               br128000 = CBR_128000,
//               br256000 = CBR_256000);

  TAutoAnswer = record
    Req : TBytes;
    Resp: TBytes;
    constructor Create(AReq, AResp: TBytes ); overload;
    constructor Create(AReq: string; AResp: TBytes ); overload;
    constructor Create(AReq: TBytes; AResp: string); overload;
    constructor Create(AReq, AResp: string ); overload;
  end;


  TComPort = class;

  {Reading thread}
  TReadThread = class(TThread)
  private
    FBuf: array[0..$FFFF] of Byte;
    FComPort: TComPort;
    FOverRead: TOverlapped;
    FRead: DWORD;
    fIsChanged: boolean;
    fSScript: TSScript ;
    FBuffer: AnsiString; // буфер накопления
    fActiveScript: boolean;
    procedure DoRead;
  protected
    procedure Execute; override;
  public
    GDataPacketCount: Integer ;
    constructor Create(ComPort: TComPort);
    destructor Destroy; override;
    procedure AutoAnswer(Buf: TBytes; len: cardinal);
    property IsChanged: boolean read fIsChanged write fIsChanged;
    property ActiveScript: boolean write fActiveScript;
    property SScript: TSScript read fSScript;
  end;

  {Reading event}
  TReadEventData = procedure(Sender: TObject; ReadBytes: array of Byte) of object;
  TOpenPortEvent = procedure(APortName: string) of object;
  TClosePortEvent = procedure(APortName: string) of object;
  //TWriteProc = procedure (WriteBytes: array of Byte) of object;

  {Com port class}
  TComPort = class
  private
    FOverWrite: TOverlapped;
    FPort: THandle;
    FPortName: String;
    FReadEvent: TNotifyEvent;
    FReadEventData: TReadEventData;
    FOpenPortEvent: TOpenPortEvent;
    FClosePortEvent: TClosePortEvent;
    FReadThread: TReadThread;
    fDictionary : TDictionary<string,TProc>;
    FAutoAnswer: TList<TAutoAnswer>;
    FOnLog       : TGetStrProc;
    class function CheckPort(APortName:string):boolean;
    procedure Log(const S: string);
    function GetIsChanged: boolean;
    procedure SetIsChanged(const Value: boolean);
    procedure SetScript(const Value: string);
    procedure SetActiveScript(const Value: boolean);
    procedure SetOnLog(const Value: TGetStrProc);
  public
    //constructor Create(PortNumber: Cardinal; BaudRate: TBaudRate); overload;
    constructor Create(APortName: string; ABaudRate: DWORD; AParity: Byte = NOPARITY; AByteSize: Byte = 8; AStopBits: Byte = ONESTOPBIT); overload;
    destructor Destroy; override;
    procedure Write(WriteBytes: array of Byte);                          overload;
    procedure Write(const WriteText: string; Encoding: TEncoding = nil); overload;
    class function GetPorts:string;
    property OnLog       : TGetStrProc read FOnLog write SetOnLog;
  published
    //property OnRead: TReadEvent read FReadEvent write FReadEvent;
    property OnRead: TNotifyEvent read FReadEvent write FReadEvent;
    property OnOpen: TOpenPortEvent read FOpenPortEvent write FOpenPortEvent;
    property OnClose: TClosePortEvent read FClosePortEvent write FClosePortEvent;
    property PortName: String read FPortName;
    property AutoAnswer: TList<TAutoAnswer> read FAutoAnswer ;
    property IsChanged: boolean read GetIsChanged write SetIsChanged;
    property Script: string write SetScript;
    property ActiveScript: boolean write SetActiveScript;
    property ReadThread: TReadThread read FReadThread;

  end;

implementation

constructor TReadThread.Create(ComPort: TComPort);
begin
  fActiveScript:= false;
  FComPort := ComPort;
  ZeroMemory(@FOverRead, SizeOf(FOverRead));

  {Event}
  FOverRead.hEvent := CreateEvent(nil, True, False, nil);

  if FOverRead.hEvent = Null then
    raise EComPortError.Create('Error creating read event');

  fisChanged:= false;

  fSScript:= TSScript.Create ;
//fSScript.OnSendData := SendData;   // метод потока для отправки
//fSScript.OnGetData := GetData;     // метод потока для получения

  inherited Create(False);
end;

destructor TReadThread.Destroy;
begin
  fSScript.Free;
  CloseHandle(FOverRead.hEvent);

  inherited Destroy;
end;

function FindPattern(const Buffer, Pattern: TBytes; StartPos: Integer = 0): Integer;
var
  i, j: Integer;
  BufferLen, PatternLen: Integer;
begin
  Result := -1;

  // Получаем длины массивов
  BufferLen := Length(Buffer);
  PatternLen := Length(Pattern);

  // Проверка на пустой образец
  if PatternLen = 0 then
  begin
    Result := 0;
    Exit;
  end;

  // Проверка корректности StartPos
  if (StartPos < 0) or (StartPos >= BufferLen) then
    Exit;

  // Проверка, если образец длиннее доступной части буфера
  if PatternLen > (BufferLen - StartPos) then
    Exit;

  // Поиск образца в буфере, начиная с указанной позиции
  for i := StartPos to BufferLen - PatternLen do
  begin
    // Проверяем возможное совпадение
    for j := 0 to PatternLen - 1 do
    begin
      if Buffer[i + j] <> Pattern[j] then
        Break;

      // Если дошли до конца образца - найдено совпадение
      if j = PatternLen - 1 then
      begin
        Result := i;
        Exit;
      end;
    end;
  end;
end;


procedure TReadThread.Execute;
var
  ComStat: TComStat;
  dwMask, dwError: DWORD;
  DynArray: TBytes;
begin
  FreeOnTerminate := True;

  while not Terminated do
  begin
    if not WaitCommEvent(FComPort.FPort, dwMask, @FOverRead) then
    begin
      if GetLastError = ERROR_IO_PENDING then
        WaitForSingleObject(FOverRead.hEvent, INFINITE)
      else
        raise EComPortError.Create('Error waiting port ' + FComPort.PortName
          + ' event');
    end;

    if not ClearCommError(FComPort.FPort, dwError, @ComStat) then
      raise EComPortError.Create('Error clearing port ' + FComPort.PortName);

    FRead := ComStat.cbInQue;

    if FRead > 0 then
    begin
      if not ReadFile(FComPort.FPort, FBuf, FRead, FRead, @FOverRead) then
        raise EComPortError.Create('Error reading port ' + FComPort.PortName);

      CB.WriteData(FBuf, FRead );

      TInterlocked.Increment(GDataPacketCount);
      // Установка размера динамического массива
      SetLength(DynArray, FRead);

      // Копирование данных
      if FRead > 0 then
        Move(FBuf[0], DynArray[0], FRead);
      AutoAnswer(DynArray, FRead );

    end;
  end; {while}
end;

procedure TReadThread.AutoAnswer(Buf: TBytes; len: cardinal);
var
  NewData: AnsiString;
  DelimPos: Integer;
  Line: AnsiString;
  Response: string;
begin


  if fActiveScript then
    begin
      // Добавляем новые данные в буфер
      SetString(NewData, PAnsiChar(@Buf[0]), len);
      FBuffer := FBuffer + NewData;

      // Обрабатываем все завершённые строки в буфере
      while True do
      begin
        // Ищем первый встреченный разделитель: пробел или перевод строки
        DelimPos := 0;
        // Проверяем комбинацию #13#10
        DelimPos := Pos(#13#10, FBuffer);
        if DelimPos = 0 then
          DelimPos := Pos(#10, FBuffer); // LF
        if DelimPos = 0 then
          DelimPos := Pos(#13, FBuffer); // CR
        if DelimPos = 0 then
          DelimPos := Pos(#4, FBuffer); //
        if DelimPos = 0 then
          DelimPos := Pos(' ', FBuffer); // пробел

        if DelimPos = 0 then
          Break; // разделитель не найден, ждём новые данные

        // Извлекаем строку до разделителя (без самого разделителя)
        Line := Copy(FBuffer, 1, DelimPos - 1);
        // Удаляем из буфера обработанную часть вместе с разделителем
        Delete(FBuffer, 1, DelimPos);
        // Если разделитель был #13#10, удаляем ещё и #10 (т.к. #13 уже удалён,
        // а #10 остался после удаления #13#10? Нет, мы удалили оба символа, т.к. Pos нашёл #13#10, длина 2,
        // но мы удалили DelimPos символов (2), поэтому корректно.
        // Однако если мы искали #10 отдельно, то удалили только его.
        // Проверим, не остался ли после удаления #13 лишний #10?
        // В случае комбинации #13#10 мы удалили оба, т.к. DelimPos указывал на позицию #13, а длина 2.
        // В случае отдельного #10 или #13 удалили один символ, что тоже верно.

        // Передаём строку в скрипт
        try
          if Line <> '' then
          begin
            Response := fSScript.ExecuteHandler(string(Line));
            if Response <> '' then
              FComPort.Write(Response+#10);
          end;
        except
          on E: Exception do
            // логирование ошибки
        end;

        // Продолжаем цикл, возможно в буфере есть ещё одна строка
      end;
    end;
end;

procedure TReadThread.DoRead;
//var
//  arrBytes: array of Byte;
//  i: Integer;
begin
//  if Assigned(FComPort.FReadEvent) then
//    begin
//      FComPort.FReadEvent(Self);
//    end;
  fIsChanged:= true;
end;

constructor TComPort.Create(APortName: string; ABaudRate: DWORD; AParity,
  AByteSize, AStopBits: Byte);
var
  Dcb: TDcb;
begin
  inherited Create;

  ZeroMemory(@FOverWrite, SizeOf(FOverWrite));

  var portnum:= APortName.Replace('COM', '').ToInteger;
     case  portnum of
       1..10:  FPortName := APortName;
       else    FPortName :=('\\.\' + APortName);
     end;
//  FPortName := APortName;

  {Open port}
  FPort := CreateFile(PChar(PortName),
    GENERIC_READ or GENERIC_WRITE, 0, nil,
    OPEN_EXISTING, FILE_FLAG_OVERLAPPED, 0);

  if FPort = INVALID_HANDLE_VALUE then
    raise EComPortError.Create('Error opening port ' + PortName);

  try
    {Set port state}
    if not GetCommState(FPort, Dcb) then
      raise EComPortError.Create('Error setting port ' + PortName + ' state');

    Dcb.BaudRate := ABaudRate;
    Dcb.Parity := AParity;
    Dcb.ByteSize := AByteSize;
    Dcb.StopBits := AStopBits;

    if not SetCommState(FPort, Dcb) then
      raise EComPortError.Create('Error setting port ' + PortName + ' state');

    {Purge port}
    if not PurgeComm(FPort, PURGE_TXCLEAR or PURGE_RXCLEAR) then
      raise EComPortError.Create('Error purging port ' + PortName);

    {Set mask}
    if not SetCommMask(FPort, EV_RXCHAR) then
      raise EComPortError.Create('Error setting port ' + PortName + ' mask');

    FOverWrite.hEvent := CreateEvent(nil, True, False, nil);

    if FOverWrite.hEvent = Null then
      raise EComPortError.Create('Error creating write event');

    {Reading thread}
    FReadThread := TReadThread.Create(Self);
  except
    CloseHandle(FOverWrite.hEvent);
    CloseHandle(FPort);
    raise;
  end;
  FAutoAnswer:= TList<TAutoAnswer>.Create;
end;

destructor TComPort.Destroy;
begin
  if Assigned(FReadThread) then
    FReadThread.Terminate;
    
  CloseHandle(FOverWrite.hEvent);
  CloseHandle(FPort);

    if Assigned(FClosePortEvent) then
      FClosePortEvent(self.FPortName)  ;

   OnRead := nil;
   OnClose:= nil;

   FAutoAnswer.Free;
  inherited Destroy;
end;

function TComPort.GetIsChanged: boolean;
begin
//  result:= FReadThread.IsChanged;
  result:= TInterlocked.Exchange(FReadThread.GDataPacketCount, 0)>0; ;
end;

procedure TComPort.SetActiveScript(const Value: boolean);
begin
  FReadThread.ActiveScript:= Value  ;
end;

procedure TComPort.SetIsChanged(const Value: boolean);
begin
  FReadThread.IsChanged := Value ;
end;

procedure TComPort.SetOnLog(const Value: TGetStrProc);
begin
  FOnLog := Value;
  FReadThread.fSScript.onLog:= Value;
end;

procedure TComPort.SetScript(const Value: string);
begin

  self.FReadThread.fSScript.Script:= Value ;
end;

class function TComPort.GetPorts: string;
var
  vPortName: string;
  i: integer;
  PortAvaible: boolean ;
begin
 // сканируем доступные порты
   for i:= 1 to 64 do
   begin
     vPortName:= ('COM' + inttostr(i)) ;
     case  i of
       1..10:  PortAvaible:= CheckPort(vPortName);
       else    PortAvaible:= CheckPort('\\.\' + vPortName);
     end;

     if PortAvaible then result:= result+vPortName+sLineBreak;

   end;
end;

procedure TComPort.Log(const S: string);
begin
  if assigned(FOnLog) then
    FOnLog(s);
end;

class function TComPort.CheckPort(APortName: string): boolean;
var
  CommH : hFile;
begin
  result := true;

  CommH := CreateFile(PWideChar(APortName), GENERIC_READ or GENERIC_WRITE,
                0, nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);

  if (CommH = INVALID_HANDLE_VALUE) then
  begin
    result:=false;
  end ;
 CloseHandle(CommH);
end;

procedure TComPort.Write(WriteBytes: array of Byte);
var
  dwWrite: DWORD;
  len: DWORD;
begin
  len := Length(WriteBytes);
  if len > 0 then
  begin
    // В WriteFile нужно передавать первый элемент массива по ссылке: WriteBytes[0]
    if (not WriteFile(FPort, WriteBytes[0], len, dwWrite, @FOverWrite))
    and (GetLastError <> ERROR_IO_PENDING) then
      raise EComPortError.Create('Error writing port ' + PortName);
  end;
end;

procedure TComPort.Write(const WriteText: string; Encoding: TEncoding = nil);
var
  Bytes: TBytes;
begin
  if WriteText = '' then Exit;

  // Если кодировка не задана, используем ANSI (подойдет для обычного текста)
  if Encoding = nil then
    Encoding := TEncoding.ANSI;

  // Преобразуем строку в массив байт
  Bytes := Encoding.GetBytes(WriteText);

  // Вызываем ваш исходный метод для отправки байт
  // Используем, чтобы передать открытый массив, если ваш метод принимает "array of Byte"
  if Length(Bytes) > 0 then
//    Write(Slice(Bytes[0], Length(Bytes)));
    Write(Bytes);
end;

{ TAutoAnswer }

constructor TAutoAnswer.Create(AReq, AResp: TBytes);
begin
  self.Req:= AReq ;
  self.Resp:= AResp ;
end;

constructor TAutoAnswer.Create(AReq, AResp: string);
begin
  self.Req := StringToBytes(AReq ) ;
  self.Resp:= StringToBytes(AResp) ;
end;

constructor TAutoAnswer.Create(AReq: TBytes; AResp: string);
begin
  self.Req:= AReq ;
  self.Resp:= StringToBytes(AResp) ;
end;

constructor TAutoAnswer.Create(AReq: string; AResp: TBytes);
begin
  self.Req := StringToBytes(AReq ) ;
  self.Resp:= AResp ;
end;

end.
