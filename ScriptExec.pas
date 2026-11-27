unit ScriptExec;

{ ������ ��� ���������� � ���������� �������� Lape � ���������� ����������.
  ������ ������ ������������ ���������� ���������� InputData � OutputData.
  ��� ������ ExecuteHandler(Input) � InputData ���������� ������� ������,
  ����������� �������� ���� �������, � ��������� ������ �� OutputData. }

interface

uses
  lptypes, lpcompiler, lpparser, lpvartypes, lputils, lpinterpreter,
  Winapi.Windows, System.SysUtils, System.Classes, System.SyncObjs,
  lpmessages;

type

  // ���������� ������ ����������
  TSScript = class;

  // Watchdog: stops the Lape runner when the script exceeds its time limit
  // or when TSScript.Stop is called from another thread. It must not take
  // TSScript.FLock: ExecuteHandler holds that lock for the whole run.
  TScriptWatchdog = class(TThread)
  private
    FOwner: TSScript;
    FRunner: TLapeCodeRunner;
    FTimeoutMs: Cardinal;
    FStoppedByUser: Boolean;
    FTimedOut: Boolean;
    procedure StopRunner;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TSScript; ARunner: TLapeCodeRunner;
      ATimeoutMs: Cardinal);
    property StoppedByUser: Boolean read FStoppedByUser;
    property TimedOut: Boolean read FTimedOut;
  end;

  TOnErrScriptCompile = procedure(ACol, ALine: cardinal; ErrMsg: string) of object;

  // ������� ��� ������ � COM-������ (��������������� �����)
  TSendDataProc = procedure(const Data: string) of object;
  TGetDataFunc = function: string of object;

  TSScript = class
  private
    fScript: string;

    fCompiler: TLapeCompiler;
    fCodeRunner: TLapeCodeRunner;
    fScriptCompiled: Boolean;

    // ���������� ���������� ��� ������ ������� �� ��������
    fInputData: string;
    fOutputData: string;

    // ������� ��� ��������/��������� ������
    FSendProc: TSendDataProc;
    FGetFunc: TGetDataFunc;

//    fScriptResult: TTestResult;
    fOnCompileError: TOnErrScriptCompile;
    fOutMessage: string;

    FOnLog       : TGetStrProc;

    // Compile приходит из UI, ExecuteHandler — из потока чтения COM-порта
    FLock: TCriticalSection;

    // Timeout/cancellation: Stop() only signals FStopEvent, so it can be
    // called while ExecuteHandler owns FLock. The watchdog waits on both
    // events and calls TLapeCodeRunner.Stop directly on the stable runner.
    FStartEvent: TEvent;
    FStopEvent: TEvent;
    FDoneEvent: TEvent;
    FExecTimeoutMs: Cardinal;
    FStoppedByUser: Boolean;
    FTimedOut: Boolean;

    // ���������� ������, ������� ����� ���������������� � �������
    procedure SendData(const Data: string);
    function GetData: string;
    procedure SetScript(const Value: string);
    procedure SetOnLog(const Value: TGetStrProc);
  public
    constructor Create;
    destructor Destroy; override;

    // ���������� ������� (���� ���)
    function Compile(const AScript: string): Boolean;

    // ���������� ����������� � ��������� ������� ������ � ��������� ����������
    function ExecuteHandler(const Input: string): string;

    // ��������� ���������� (���� ������ ����������� �����)
    procedure Stop;

    // ����� ��� ���������� ������������ ���������� ������� (��� ����������)
    procedure AGM(Met: string; proc: pointer);

    // �������� ��� ��������� ��������
    property OnSendData: TSendDataProc read FSendProc write FSendProc;
    property OnGetData: TGetDataFunc read FGetFunc write FGetFunc;

//    property ScriptResult: TTestResult read fScriptResult write fScriptResult;
    property OutMessage: string read fOutMessage write fOutMessage;
    property OnCompileError: TOnErrScriptCompile read fOnCompileError write fOnCompileError;
    property Script: string read fScript write SetScript;

    property OnLog       : TGetStrProc read FOnLog write SetOnLog;

    // Maximum time for one ExecuteHandler call, in milliseconds (default 5000)
    property ExecTimeoutMs: Cardinal read FExecTimeoutMs write FExecTimeoutMs;
  end;

implementation

// === ��������� ��������� Write/WriteLn (����� �������������� ��� ������ � ���) ===
procedure _Write(const Params: PParamArray); {$IFDEF Lape_CDECL}cdecl;{$ENDIF}
begin
  // ����� ����� ����������� ����� � ���
end;

procedure _WriteLn(const Params: PParamArray); {$IFDEF Lape_CDECL}cdecl;{$ENDIF}
begin
  // ����������
end;

{ TSScript }
constructor TScriptWatchdog.Create(AOwner: TSScript; ARunner: TLapeCodeRunner;
  ATimeoutMs: Cardinal);
begin
  inherited Create(False); // AfterConstruction starts the thread once
  FOwner := AOwner;
  FRunner := ARunner;
  FTimeoutMs := ATimeoutMs;
  FStoppedByUser := False;
  FTimedOut := False;
end;

procedure TScriptWatchdog.StopRunner;
begin
  if FRunner = nil then Exit;
  try
    FRunner.Stop;
  except
    // Best-effort cancellation; the runner may be between internal states.
  end;
end;

procedure TScriptWatchdog.Execute;
var
  Handles: array[0..1] of THandle;
  WaitRes: Cardinal;
begin
  // Do not stop the runner before Run() has actually started: Run()
  // resets FRunning to bTrue at its entry.
  FOwner.FStartEvent.WaitFor(INFINITE);

  Handles[0] := FOwner.FStopEvent.Handle;
  Handles[1] := FOwner.FDoneEvent.Handle;
  WaitRes := WaitForMultipleObjects(2, @Handles[0], False, FTimeoutMs);
  case WaitRes of
    WAIT_OBJECT_0:
      begin
        FStoppedByUser := True;
        FOwner.FStoppedByUser := True;
        StopRunner;
      end;
    WAIT_OBJECT_0 + 1:
      ; // normal completion
    WAIT_TIMEOUT:
      begin
        FTimedOut := True;
        FOwner.FTimedOut := True;
        StopRunner;
      end;
  end;
end;


constructor TSScript.Create;
begin
  inherited Create;
  FLock := TCriticalSection.Create;
  fCompiler := nil;
  fCodeRunner := nil;
  fScriptCompiled := False;
  fInputData := '';
  fOutputData := '';
  FSendProc := nil;
  FGetFunc := nil;
  fOnCompileError := nil;
  fOutMessage := '';
  FOnLog := nil;
  FStartEvent := TEvent.Create(nil, False, False, '');
  FStopEvent := TEvent.Create(nil, False, False, '');
  FDoneEvent := TEvent.Create(nil, False, False, '');
  FExecTimeoutMs := 5000;
  FStoppedByUser := False;
  FTimedOut := False;
end;

destructor TSScript.Destroy;
begin
  FLock.Enter;
  try
    FreeAndNil(fCodeRunner);
    FreeAndNil(fCompiler);
  finally
    FLock.Leave;
  end;
  FreeAndNil(FStartEvent);
  FreeAndNil(FStopEvent);
  FreeAndNil(FDoneEvent);
  FreeAndNil(FLock);
  inherited;
end;

// === ���������� ������, ���������� �� ������� ===
procedure TSScript.SendData(const Data: string);
begin
  if Assigned(FSendProc) then
    FSendProc(Data);
end;

procedure TSScript.SetScript(const Value: string);
begin
  if Compile(Value) then
  fScript := Value;
end;

function TSScript.GetData: string;
begin
  if Assigned(FGetFunc) then
    Result := FGetFunc()
  else
    Result := '';
end;

procedure TSScript.SetOnLog(const Value: TGetStrProc);
begin
  FLock.Enter;
  try
    FOnLog := Value;
  finally
    FLock.Leave;
  end;
end;

// === ���������� ������� ===
function TSScript.Compile(const AScript: string): Boolean;
var
  M: TMethod;
begin
  FLock.Enter;
  try
    Result := False;
    fScriptCompiled := False;
    // ����������� ���������� �������
  FreeAndNil(fCodeRunner);
  FreeAndNil(fCompiler);

  fCompiler := TLapeCompiler.Create(TLapeTokenizerString.Create(AScript));
  try
    // ������������ ���������� ���������� ��� ������ �������
    fCompiler.addGlobalVar('string', @fInputData, 'InputData');
    fCompiler.addGlobalVar('string', @fOutputData, 'OutputData');

    // ������������ ��������� Write/WriteLn
    fCompiler.addGlobalMethod('procedure _Write(s: String); override;', @_Write, nil);
    fCompiler.addGlobalMethod('procedure _WriteLn; override;', @_WriteLn, nil);

    // ������������ ���� ������ ��� ������ ������� (� ��������� Self)
    M.Code := @TSScript.SendData;
    M.Data := Self;
    fCompiler.addGlobalMethod('procedure SendData(Data: string);', M);

    M.Code := @TSScript.GetData;
    M.Data := Self;
    fCompiler.addGlobalMethod('function GetData: string;', M);

    // ����������� ������������� Lape
    InitializePascalScriptBasics(fCompiler, [psiTypeAlias]);
    ExposeGlobals(fCompiler);

    // �����������
    if fCompiler.Compile() then
    begin
      fCodeRunner := TLapeCodeRunner.Create(fCompiler.Emitter);
      fScriptCompiled := True;
      Result := True;
    end
    else
    begin
      fScriptCompiled := False;
      // ������ ���������� � ����� ����������� ������� ���������� ����� ����������,
      // �� ���������� �� ����������� ���������� ��� �������, ������� ������������ ����� except ����
    end;
  except
    on E: Exception do
    begin
      fScriptCompiled := False;
      if E is lpException then
      begin
        if Assigned(fOnCompileError) then
          with lpException(E) do
            fOnCompileError(DocPos.Col, DocPos.Line, 'TSScript.Compile: ' + Error);
      end
      else
      begin
        // ����� �������� ����� ���������
        if Assigned(fOnCompileError) then
          fOnCompileError(0, 0, 'TSScript.Compile: ' + E.Message);
      end;
    end;
  end;
  finally
    FLock.Leave;
  end;
end;

// === ���������� ����������� � ��������� ������� ������ ===
function TSScript.ExecuteHandler(const Input: string): string;
var
  Runner: TLapeCodeRunner;
  Watchdog: TScriptWatchdog;
begin
  Result := '';
  fOutMessage := '';
  FLock.Enter;
  try
    if not fScriptCompiled or (fCodeRunner = nil) then
      raise Exception.Create('TSScript.ExecuteHandler: Script not compiled. Call Compile first.');

    fInputData := Input;
    fOutputData := '';

    FStoppedByUser := False;
    FTimedOut := False;
    FStartEvent.ResetEvent;
    FStopEvent.ResetEvent;
    FDoneEvent.ResetEvent;

    Runner := fCodeRunner;
    Watchdog := TScriptWatchdog.Create(Self, Runner, FExecTimeoutMs);
    try
      try
        FStartEvent.SetEvent;
        Runner.Run(0, nil);
        Result := fOutputData;
      except
        on E: Exception do
        begin
          fOutMessage := 'TSScript.ExecuteHandler: ' + E.Message;
          Result := '';
        end;
      end;
    finally
      // Wake the watchdog and wait for it before FLock is released:
      // fCodeRunner must stay alive while Stop() can still be called.
      FStartEvent.SetEvent; // in case Run() raised before it was signalled
      FDoneEvent.SetEvent;
      Watchdog.WaitFor;
      Watchdog.Free;
    end;

    if FTimedOut then
    begin
      fOutMessage := 'TSScript.ExecuteHandler: script timeout after ' +
        IntToStr(FExecTimeoutMs) + ' ms';
      Result := '';
    end
    else if FStoppedByUser then
    begin
      fOutMessage := 'TSScript.ExecuteHandler: script stopped by TSScript.Stop';
      Result := '';
    end;
  finally
    FLock.Leave;
  end;
end;

procedure TSScript.Stop;
begin
  // Do not enter FLock: ExecuteHandler holds it for the entire script run.
  // A stop requested while no script is running is ignored at the next run.
  if FStopEvent <> nil then
    FStopEvent.SetEvent;
end;

procedure TSScript.AGM(Met: string; proc: pointer);
begin
  FLock.Enter;
  try
    if Assigned(fCompiler) then
      fCompiler.addGlobalMethod(Met, proc, nil);
  finally
    FLock.Leave;
  end;
end;

end.
