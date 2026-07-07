unit ScriptExec;

{ Модуль для компиляции и выполнения скриптов Lape с поддержкой автоответа.
  Скрипт должен использовать глобальные переменные InputData и OutputData.
  При вызове ExecuteHandler(Input) в InputData помещается входная строка,
  выполняется основной блок скрипта, и результат берётся из OutputData. }

interface

uses
  lptypes, lpcompiler, lpparser, lpvartypes, lputils, lpinterpreter,
  Winapi.Windows, System.SysUtils, System.Classes,
  lpmessages;

type

  // Обработчик ошибки компиляции
  TOnErrScriptCompile = procedure(ACol, ALine: cardinal; ErrMsg: string) of object;

  // Колбэки для работы с COM-портом (устанавливаются извне)
  TSendDataProc = procedure(const Data: string) of object;
  TGetDataFunc = function: string of object;

  TSScript = class
  private
    fScript: string;

    fCompiler: TLapeCompiler;
    fCodeRunner: TLapeCodeRunner;
    fScriptCompiled: Boolean;

    // Глобальные переменные для обмена данными со скриптом
    fInputData: string;
    fOutputData: string;

    // Колбэки для отправки/получения данных
    FSendProc: TSendDataProc;
    FGetFunc: TGetDataFunc;

//    fScriptResult: TTestResult;
    fOnCompileError: TOnErrScriptCompile;
    fOutMessage: string;

    FOnLog       : TGetStrProc;

    // Внутренние методы, которые будут зарегистрированы в скрипте
    procedure SendData(const Data: string);
    function GetData: string;
    procedure SetScript(const Value: string);

    procedure Log(const S: string);
  public
    constructor Create;
    destructor Destroy; override;

    // Компиляция скрипта (один раз)
    function Compile(const AScript: string): Boolean;

    // Выполнение обработчика с передачей входной строки и возвратом результата
    function ExecuteHandler(const Input: string): string;

    // Остановка выполнения (если скрипт выполняется долго)
    procedure Stop;

    // Метод для добавления произвольных глобальных функций (для расширения)
    procedure AGM(Met: string; proc: pointer);

    // Свойства для установки колбэков
    property OnSendData: TSendDataProc read FSendProc write FSendProc;
    property OnGetData: TGetDataFunc read FGetFunc write FGetFunc;

//    property ScriptResult: TTestResult read fScriptResult write fScriptResult;
    property OutMessage: string read fOutMessage write fOutMessage;
    property OnCompileError: TOnErrScriptCompile read fOnCompileError write fOnCompileError;
    property Script: string read fScript write SetScript;

    property OnLog       : TGetStrProc read FOnLog write FOnLog;
  end;

implementation

// === Системные процедуры Write/WriteLn (можно переопределить для вывода в лог) ===
procedure _Write(const Params: PParamArray); {$IFDEF Lape_CDECL}cdecl;{$ENDIF}
begin
  // Здесь можно реализовать вывод в лог
end;

procedure _WriteLn(const Params: PParamArray); {$IFDEF Lape_CDECL}cdecl;{$ENDIF}
begin
  // Аналогично
end;

{ TSScript }

constructor TSScript.Create;
begin
  fCompiler := nil;
  fCodeRunner := nil;
  fScriptCompiled := False;
  fInputData := '';
  fOutputData := '';
//  fScriptResult := TBAD;
  FSendProc := nil;
  FGetFunc := nil;
  fOnCompileError := nil;
  fOutMessage := '';
end;

destructor TSScript.Destroy;
begin
  FreeAndNil(fCodeRunner);
  FreeAndNil(fCompiler);
  inherited;
end;

// === Внутренние методы, вызываемые из скрипта ===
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

procedure TSScript.Log(const S: string);
begin
  if assigned(FOnLog) then
    FOnLog(s);
end;

// === Компиляция скрипта ===
function TSScript.Compile(const AScript: string): Boolean;
var
  M: TMethod;
begin
  Result := False;
  // Освобождаем предыдущие объекты
  FreeAndNil(fCodeRunner);
  FreeAndNil(fCompiler);

  fCompiler := TLapeCompiler.Create(TLapeTokenizerString.Create(AScript));
  try
    // Регистрируем глобальные переменные для обмена данными
    fCompiler.addGlobalVar('string', @fInputData, 'InputData');
    fCompiler.addGlobalVar('string', @fOutputData, 'OutputData');

    // Регистрируем системные Write/WriteLn
    fCompiler.addGlobalMethod('procedure _Write(s: String); override;', @_Write, nil);
    fCompiler.addGlobalMethod('procedure _WriteLn; override;', @_WriteLn, nil);

    // Регистрируем наши методы как методы объекта (с передачей Self)
    M.Code := @TSScript.SendData;
    M.Data := Self;
    fCompiler.addGlobalMethod('procedure SendData(Data: string);', M);

    M.Code := @TSScript.GetData;
    M.Data := Self;
    fCompiler.addGlobalMethod('function GetData: string;', M);

    // Стандартная инициализация Lape
    InitializePascalScriptBasics(fCompiler, [psiTypeAlias]);
    ExposeGlobals(fCompiler);

    // Компилируем
    if fCompiler.Compile() then
    begin
      fCodeRunner := TLapeCodeRunner.Create(fCompiler.Emitter);
      fScriptCompiled := True;
      Result := True;
    end
    else
    begin
      fScriptCompiled := False;
      // Ошибка компиляции – можно попробовать извлечь информацию через исключение,
      // но компилятор не выбрасывает исключение при неудаче, поэтому обрабатываем через except ниже
    end;
  except
    on E: Exception do
    begin
      fScriptCompiled := False;
      if E is lpException then
      begin
        if Assigned(fOnCompileError) then
          with lpException(E) do
            fOnCompileError(DocPos.Col, DocPos.Line, Error);
      end
      else
      begin
        // Можно передать общее сообщение
        if Assigned(fOnCompileError) then
          fOnCompileError(0, 0, E.Message);
      end;
    end;
  end;
end;

// === Выполнение обработчика с передачей входных данных ===
function TSScript.ExecuteHandler(const Input: string): string;
begin
  Result := '';
  if not fScriptCompiled or (fCodeRunner = nil) then
    raise Exception.Create('Script not compiled. Call Compile first.');

  // Передаём данные в скрипт через глобальные переменные
  fInputData := Input;
  fOutputData := '';   // очищаем результат

  try
    // Запускаем выполнение основного блока скрипта
    fCodeRunner.Run(0, 0);
    Result := fOutputData;
  except
    on E: Exception do
    begin
      // Можно залогировать ошибку, например, через fOutMessage
      fOutMessage := 'Script execution error: ' + E.Message;
      Result := ''; // или оставляем пустым
    end;
  end;
end;

// === Остановка выполнения (если поддерживается) ===
procedure TSScript.Stop;
begin
  if Assigned(fCodeRunner) then
    fCodeRunner.Stop;
end;

// === Добавление произвольной глобальной функции ===
procedure TSScript.AGM(Met: string; proc: pointer);
begin
  if Assigned(fCompiler) then
    fCompiler.addGlobalMethod(Met, proc, nil);
end;

end.
