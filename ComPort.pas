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
  , Classes
  , CircularBuffer
  , System.SyncObjs
  , ScriptExec
  , LineUtils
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

  TComPort = class;

  {Reading thread}
  TReadThread = class(TThread)
  private
    FBuf: array[0..$FFFF] of Byte;
    FComPort: TComPort;
    FOverRead: TOverlapped;
    FReadEventHandle: THandle;
    FRead: DWORD;
    fSScript: TSScript;
    FBuffer: AnsiString; // буфер накопления строк для скрипта
    fActiveScript: boolean;
    procedure PrepareOverlapped;
    procedure ProcessScript(Buf: TBytes; len: cardinal);
    procedure LogError(const AWhere, S: string);
  protected
    procedure Execute; override;
  public
    GDataPacketCount: Integer;
    constructor Create(ComPort: TComPort);
    destructor Destroy; override;
    property ActiveScript: boolean write fActiveScript;
    property SScript: TSScript read fSScript;
  end;

  {Reading event}
  TOpenPortEvent = procedure(APortName: string) of object;
  TClosePortEvent = procedure(APortName: string) of object;
  //TWriteProc = procedure (WriteBytes: array of Byte) of object;

  {Com port class}
  TComPort = class
  private
    FOverWrite: TOverlapped;
    FWriteEventHandle: THandle;
    FPort: THandle;
    FPortName: String;
    FReadEvent: TNotifyEvent;
    FOpenPortEvent: TOpenPortEvent;
    FClosePortEvent: TClosePortEvent;
    FReadThread: TReadThread;
    FWriteLock: TCriticalSection;
    FOnLog       : TGetStrProc;
    class function CheckPort(APortName:string):boolean;
    procedure Log(const S: string);
    function GetIsChanged: boolean;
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
    property IsChanged: boolean read GetIsChanged;
    property Script: string write SetScript;
    property ActiveScript: boolean write SetActiveScript;
    property ReadThread: TReadThread read FReadThread;

  end;

implementation

constructor TReadThread.Create(ComPort: TComPort);
begin
  // Delphi сам вызовет InternalStart в AfterConstruction: Create(False) оставляет
  // поток приостановленным до конца конструктора, поэтому явный Start здесь
  // привёл бы к повторному запуску ("Cannot call Start on a running...").
  inherited Create(False);

  fActiveScript := False;
  FComPort := ComPort;
  GDataPacketCount := 0;
  FRead := 0;
  FBuffer := '';

  ZeroMemory(@FOverRead, SizeOf(FOverRead));
  FReadEventHandle := CreateEvent(nil, True, False, nil);
  if FReadEventHandle = 0 then
    raise EComPortError.Create('TReadThread.Create: Error creating read event');
  FOverRead.hEvent := FReadEventHandle;

  fSScript := TSScript.Create;

  FreeOnTerminate := False; // потоком владеет TComPort, это важно при закрытии
end;

destructor TReadThread.Destroy;
begin
  FreeAndNil(fSScript);
  if FReadEventHandle <> 0 then
    CloseHandle(FReadEventHandle);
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


procedure TReadThread.PrepareOverlapped;
begin
  // OVERLAPPED нужно обнулять перед каждой новой операцией, сохраняя только hEvent
  ZeroMemory(@FOverRead, SizeOf(FOverRead));
  FOverRead.hEvent := FReadEventHandle;
  ResetEvent(FReadEventHandle);
end;

procedure TReadThread.LogError(const AWhere, S: string);
begin
  FComPort.Log(AWhere + ': ' + S);
end;

procedure TReadThread.Execute;
var
  ComStat: TComStat;
  dwMask, dwError, dwBytes, LastError, WaitResult: DWORD;
  DynArray: TBytes;
begin
  try
    while not Terminated do
    begin
      { WaitCommEvent }
      PrepareOverlapped;
      dwMask := 0;
      if not WaitCommEvent(FComPort.FPort, dwMask, @FOverRead) then
      begin
        LastError := GetLastError;
        if LastError = ERROR_IO_PENDING then
        begin
          repeat
            WaitResult := WaitForSingleObject(FReadEventHandle, 100);
          until (WaitResult <> WAIT_TIMEOUT) or Terminated;
          if Terminated then Break;
          if not GetOverlappedResult(FComPort.FPort, FOverRead, dwBytes, False) then
          begin
            LastError := GetLastError;
            if LastError = ERROR_OPERATION_ABORTED then Break;
            LogError('TReadThread.Execute/WaitCommEvent', SysErrorMessage(LastError));
            Break;
          end;
        end
        else
        begin
          if LastError = ERROR_OPERATION_ABORTED then Break;
          raise EComPortError.Create('TReadThread.Execute: Error waiting port '
            + FComPort.PortName + ' event: ' + SysErrorMessage(LastError));
        end;
      end;

      if Terminated then Break;

      { Размер доступных данных }
      FillChar(ComStat, SizeOf(ComStat), 0);
      if not ClearCommError(FComPort.FPort, dwError, @ComStat) then
        raise EComPortError.Create('TReadThread.Execute: Error clearing port '
          + FComPort.PortName);

      dwBytes := ComStat.cbInQue;
      if dwBytes > Cardinal(Length(FBuf)) then
        dwBytes := Length(FBuf); // чтобы не переполнить фиксированный буфер
      if dwBytes = 0 then Continue;

      { ReadFile: отдельный запрос и отдельное число прочитанных байт }
      PrepareOverlapped;
      FRead := 0;
      if not ReadFile(FComPort.FPort, FBuf, dwBytes, FRead, @FOverRead) then
      begin
        LastError := GetLastError;
        if LastError = ERROR_IO_PENDING then
        begin
          repeat
            WaitResult := WaitForSingleObject(FReadEventHandle, 100);
          until (WaitResult <> WAIT_TIMEOUT) or Terminated;
          if Terminated then Break;
          if not GetOverlappedResult(FComPort.FPort, FOverRead, FRead, False) then
          begin
            LastError := GetLastError;
            if LastError = ERROR_OPERATION_ABORTED then Break;
            raise EComPortError.Create('TReadThread.Execute: Error reading port '
              + FComPort.PortName
              + ': ' + SysErrorMessage(LastError));
          end;
        end
        else
        begin
          if LastError = ERROR_OPERATION_ABORTED then Break;
          raise EComPortError.Create('TReadThread.Execute: Error reading port '
              + FComPort.PortName
            + ': ' + SysErrorMessage(LastError));
        end;
      end;

      if Terminated then Break;
      if FRead = 0 then Continue;

      CB.WriteData(FBuf, FRead);
      TInterlocked.Increment(GDataPacketCount);

      SetLength(DynArray, FRead);
      Move(FBuf[0], DynArray[0], FRead);
      ProcessScript(DynArray, FRead);
    end;
  except
    on E: Exception do
      LogError('TReadThread.Execute', E.Message); // поток больше не умирает молча
  end;
end;

procedure TReadThread.ProcessScript(Buf: TBytes; len: cardinal);
var
  NewData, Line: AnsiString;
  Response: string;
begin
  if (not fActiveScript) or (len = 0) or (len > Cardinal(Length(Buf))) then Exit;

  SetString(NewData, PAnsiChar(@Buf[0]), len);
  FBuffer := FBuffer + NewData;

  if Length(FBuffer) > 65536 then // защита от бесконечного роста без разделителей
    Delete(FBuffer, 1, Length(FBuffer) - 65536);

  while NextScriptLine(FBuffer, Line) do
  begin
    if Line = '' then Continue;

    try
      Response := fSScript.ExecuteHandler(string(Line));
      if fSScript.OutMessage <> '' then
        FComPort.Log(fSScript.OutMessage);
      if Response <> '' then
        FComPort.Write(Response + #10);
    except
      on E: Exception do
        LogError('TReadThread.ProcessScript', E.Message);
    end;
  end;
end;

constructor TComPort.Create(APortName: string; ABaudRate: DWORD; AParity,
  AByteSize, AStopBits: Byte);
var
  Dcb: TDcb;
  PortNum: Integer;
  NumText: string;
begin
  inherited Create;

  FPort := INVALID_HANDLE_VALUE;
  FWriteEventHandle := 0;
  FReadThread := nil;
  FWriteLock := TCriticalSection.Create;
  ZeroMemory(@FOverWrite, SizeOf(FOverWrite));

  FPortName := APortName;
  if not FPortName.StartsWith('\\.\') then
  begin
    NumText := FPortName.Replace('COM', '', [rfIgnoreCase]).Trim;
    if TryStrToInt(NumText, PortNum) and (PortNum <= 10) then
      FPortName := APortName
    else
      FPortName := '\\.\' + APortName;
  end;

  try
    {Open port}
    FPort := CreateFile(PChar(FPortName),
      GENERIC_READ or GENERIC_WRITE, 0, nil,
      OPEN_EXISTING, FILE_FLAG_OVERLAPPED, 0);

    if FPort = INVALID_HANDLE_VALUE then
      raise EComPortError.Create('TComPort.Create: Error opening port ' + FPortName);

    {Set port state}
    if not GetCommState(FPort, Dcb) then
      raise EComPortError.Create('TComPort.Create: Error setting port ' + FPortName + ' state');

    Dcb.BaudRate := ABaudRate;
    Dcb.Parity := AParity;
    Dcb.ByteSize := AByteSize;
    Dcb.StopBits := AStopBits;

    if not SetCommState(FPort, Dcb) then
      raise EComPortError.Create('TComPort.Create: Error setting port ' + FPortName + ' state');

    {Purge port}
    if not PurgeComm(FPort, PURGE_TXCLEAR or PURGE_RXCLEAR) then
      raise EComPortError.Create('TComPort.Create: Error purging port ' + FPortName);

    {Set mask}
    if not SetCommMask(FPort, EV_RXCHAR) then
      raise EComPortError.Create('TComPort.Create: Error setting port ' + FPortName + ' mask');

    FWriteEventHandle := CreateEvent(nil, True, False, nil);
    if FWriteEventHandle = 0 then
      raise EComPortError.Create('TComPort.Create: Error creating write event');
    FOverWrite.hEvent := FWriteEventHandle;

    {Reading thread: владелец — этот объект, поток сам себя не освобождает}
    FReadThread := TReadThread.Create(Self);
  except
    if FReadThread <> nil then
    begin
      // прервать возможно зациклившийся скрипт, чтобы поток быстро вышел
      FReadThread.SScript.Stop;
      FReadThread.Terminate;
      FReadThread.WaitFor;
      FReadThread.Free;
      FReadThread := nil;
    end;
    if FWriteEventHandle <> 0 then CloseHandle(FWriteEventHandle);
    FWriteEventHandle := 0;
    if FPort <> INVALID_HANDLE_VALUE then CloseHandle(FPort);
    FPort := INVALID_HANDLE_VALUE;
    FreeAndNil(FWriteLock);
    raise;
  end;
end;

destructor TComPort.Destroy;
begin
  if FReadThread <> nil then
  begin
    // разбудить WaitCommEvent/ReadFile, иначе WaitFor может ждать вечно
    CancelIoEx(FPort, nil);
    // скрипт может крутиться в цикле Lape — остановим его перед WaitFor
    FReadThread.SScript.Stop;
    FReadThread.Terminate;
    FReadThread.WaitFor;
    FreeAndNil(FReadThread);
  end;

  if FWriteEventHandle <> 0 then CloseHandle(FWriteEventHandle);
  if FPort <> INVALID_HANDLE_VALUE then CloseHandle(FPort);

  if Assigned(FClosePortEvent) then
    FClosePortEvent(FPortName);

  OnRead := nil;
  OnClose := nil;

  FreeAndNil(FWriteLock);
  inherited Destroy;
end;

function TComPort.GetIsChanged: boolean;
begin
  Result := False;
  if FReadThread <> nil then
    Result := TInterlocked.Exchange(FReadThread.GDataPacketCount, 0) > 0;
end;

procedure TComPort.SetActiveScript(const Value: boolean);
begin
  if FReadThread <> nil then
    FReadThread.ActiveScript := Value;
end;

procedure TComPort.SetOnLog(const Value: TGetStrProc);
begin
  FOnLog := Value;
  if FReadThread <> nil then
    FReadThread.SScript.OnLog := Value;
end;

procedure TComPort.SetScript(const Value: string);
begin
  if FReadThread <> nil then
    FReadThread.SScript.Script := Value;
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
  CommH: THandle;
begin
  CommH := CreateFile(PChar(APortName), GENERIC_READ or GENERIC_WRITE,
                0, nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);

  Result := CommH <> INVALID_HANDLE_VALUE;
  if Result then
    CloseHandle(CommH);
end;

procedure TComPort.Write(WriteBytes: array of Byte);
var
  dwWrite, LastError: DWORD;
  len: DWORD;
begin
  len := Length(WriteBytes);
  if len = 0 then Exit;

  FWriteLock.Enter;
  try
    ZeroMemory(@FOverWrite, SizeOf(FOverWrite));
    FOverWrite.hEvent := FWriteEventHandle;
    ResetEvent(FWriteEventHandle);

    if not WriteFile(FPort, WriteBytes[0], len, dwWrite, @FOverWrite) then
    begin
      LastError := GetLastError;
      if LastError = ERROR_IO_PENDING then
      begin
        // дожидаемся завершения, иначе следующий Write перезапишет OVERLAPPED
        if WaitForSingleObject(FWriteEventHandle, INFINITE) <> WAIT_OBJECT_0 then
          raise EComPortError.Create('TComPort.Write: Error writing port ' + FPortName);
        if not GetOverlappedResult(FPort, FOverWrite, dwWrite, False) then
          raise EComPortError.Create('TComPort.Write: Error writing port ' + FPortName
            + ': ' + SysErrorMessage(GetLastError));
      end
      else
        raise EComPortError.Create('TComPort.Write: Error writing port ' + FPortName
          + ': ' + SysErrorMessage(LastError));
    end;
  finally
    FWriteLock.Leave;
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

end.
