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
, HexByteStr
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
    procedure DoRead;
  protected
    procedure Execute; override;
  public
    constructor Create(ComPort: TComPort);
    destructor Destroy; override;
    procedure AutoAnswer(Buf: TBytes; len: cardinal);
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
    class function CheckPort(APortName:string):boolean;
  public
    //constructor Create(PortNumber: Cardinal; BaudRate: TBaudRate); overload;
    constructor Create(APortName: string; ABaudRate: DWORD; AParity: Byte = NOPARITY; AByteSize: Byte = 8; AStopBits: Byte = ONESTOPBIT); overload;
    destructor Destroy; override;
    procedure Write(WriteBytes: array of Byte);
    class function GetPorts:string;
  published
    //property OnRead: TReadEvent read FReadEvent write FReadEvent;
    property OnRead: TNotifyEvent read FReadEvent write FReadEvent;
    property OnOpen: TOpenPortEvent read FOpenPortEvent write FOpenPortEvent;
    property OnClose: TClosePortEvent read FClosePortEvent write FClosePortEvent;
    property PortName: String read FPortName;
    property AutoAnswer: TList<TAutoAnswer> read FAutoAnswer ;
  end;

implementation

constructor TReadThread.Create(ComPort: TComPort);
begin
  FComPort := ComPort;
  ZeroMemory(@FOverRead, SizeOf(FOverRead));

  {Event}
  FOverRead.hEvent := CreateEvent(nil, True, False, nil);

  if FOverRead.hEvent = Null then
    raise EComPortError.Create('Error creating read event');

  inherited Create(False);
end;

destructor TReadThread.Destroy;
begin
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

      //Synchronize(DoRead);
      CB.WriteData(FBuf, FRead );
      Synchronize(DoRead);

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
var sample: TBytes;
begin
  //sample:= [ord('H')];
  for var bts in FComPort.FAutoAnswer do
    begin
      if FindPattern(Buf, bts.Req)<>-1 then  FComPort.Write(bts.Resp+ [10])  ;
    end;
end;

procedure TReadThread.DoRead;
var
  arrBytes: array of Byte;
  i: Integer;
begin
  if Assigned(FComPort.FReadEvent) then
    begin
      FComPort.FReadEvent(Self);
    end;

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

   FAutoAnswer.Free;
  inherited Destroy;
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
begin
  if  (not WriteFile(FPort, WriteBytes, SizeOf(WriteBytes), dwWrite, @FOverWrite))
  and (GetLastError <> ERROR_IO_PENDING) then
    raise EComPortError.Create('Error writing port ' + PortName);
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
