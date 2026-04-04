unit ScriptExec;

interface

uses
  lptypes, lpcompiler, lpparser, lpvartypes, lputils, lpinterpreter
, Winapi.Windows, System.SysUtils, System.Classes

, lpmessages
//, Core.Main
//, Core.Common //  MSecToStr
  ;

type
  TTestResult = (TGOOD, TNVGOOD, TBAD, TSTOPPED, TMAINTENANSE, TERROR);
  TOnErrScriptCompile = procedure(ACol, ALine: cardinal; ErrMsg: string)of object;

  TSScript = class
  private
    //fScriptOk:boolean;
    fScriptResult: TTestResult;
    fOnCompileError: TOnErrScriptCompile ;
    fCompiler: TLapeCompiler;
    fCodeRunner : TLapeCodeRunner;
    fOutMessage : string;

    //fOnErrScriptCompile : TOnErrScriptCompile ;
  public
    constructor Create;
    destructor Destroy;  override;

    //property ScriptOk: boolean read fScriptOk write fScriptOk;
    property ScriptResult: TTestResult read fScriptResult write fScriptResult;
    //procedure SetScriptResult(const Value: TTestResult; const Msg: string = '');
    property OnCompileError: TOnErrScriptCompile read fOnCompileError write fOnCompileError;
    //function Compile
    procedure AGM(Met: string; proc: pointer);
    function RunScr(AScript: string; DoExec: boolean=true): TTestResult;
    procedure Stop;
    property OutMessage: string read fOutMessage write fOutMessage;
  end;
implementation

procedure _Write(const Params: PParamArray); {$IFDEF Lape_CDECL}cdecl;{$ENDIF}
begin
 // with TfmLapeTest(Params^[0]) do
    //MCore.LogOut(PlpString(Params^[1])^);
end;

procedure _WriteLn(const Params: PParamArray); {$IFDEF Lape_CDECL}cdecl;{$ENDIF}
begin
//    var s:= PlpString(Params^[1])^;
//
//    MCore.LogOut(s);
end;

{ TSScript }

constructor TSScript.Create;
begin

end;

destructor TSScript.Destroy;
begin

  inherited;
end;

procedure TSScript.AGM(Met: string; proc: pointer);
begin
  fCompiler.addGlobalMethod(Met, proc, nil);
end;

function TSScript.RunScr(AScript: string; DoExec: boolean=true):TTestResult;
var
  T: UInt64;
  Parser   : TLapeTokenizerBase;
begin
  fCompiler := nil;
  result:= TBAD;
  try
    //MCore.SScript.OutMessage:='';

    fCompiler := TLapeCompiler.Create(TLapeTokenizerString.Create(AScript));

    //Compiler.OnHint

    fCompiler.addGlobalMethod('procedure _Write(s: String); override;', @_Write, nil);
    fCompiler.addGlobalMethod('procedure _WriteLn; override;', @_WriteLn, nil);

//    AGM('function CheckVar(Addr, Res: UInt32):boolean; overload;' , @_CheckReg);
//    AGM('function CheckVar(VarName: string; Res: UInt32):boolean; overload;', @_CheckVar);
//    AGM('function GetVaR(Addr: UInt32): UInt32 ; overload;', @_GetVal);
//    AGM('function GetVaR(AName: string) : UInt32 ; overload;', @_GetVaR);
//    AGM('function GetCNTRDN : UInt32 ; ', @GetCNTRDN);
//    AGM('procedure CheckCNTRDN(Max: UInt32) ; ', @CheckCNTRDN);
//    AGM('procedure CntInc;', @CntInc);
//    AGM('procedure Conf(value, param: string);', @Conf);
//    AGM('procedure HBP(value, param: string); overload;', @HBP);
//    AGM('procedure SBP(value, param: string); overload;', @SBP);
//    AGM('procedure HBP(value: string; param: UInt32); overload;', @HBPInt);
//    AGM('procedure SBP(value: string; param: UInt32); overload;', @SBPInt);
//    AGM('procedure JTAGSpeed(value: UInt32);', @JTAGSpeed);
//    AGM('procedure LoadBin(AName: string; Addr: UInt32);', @LoadBin);
//    AGM('procedure LoadElf(AName: string);', @LoadElf);
//    AGM('procedure LoadFile(AName: string; Addr: UInt32);', @LoadFile);
//    AGM('procedure SaveFile(AName: string; Addr, size: UInt32); overload;', @SaveFileAddr);
//    AGM('procedure SaveFile(AName: string; VarName: string; size: UInt32); overload;', @SaveFileVar);
//    AGM('procedure SaveBin(AName: string; Addr, size: UInt32); overload;', @SaveBinAddr);
//    AGM('procedure SaveBin(AName: string; VarName: string; size: UInt32); overload;', @SaveBinVar);
//    AGM('function MCMD(const s: string):boolean;', @MCMD);
//    AGM('procedure _Sleep(ATime: UInt32);', @MySleep);
//    AGM('function RD(count: UInt32): string;', @RD);
//    AGM('procedure WR(s: string);', @WR);
//    AGM('procedure Reset;', @Reset);
//    AGM('function RunApp(Timeout: UInt32=0): boolean ;', @RunApp);
//    AGM('procedure SelCore(CoreName: string);', @SelCore);
//    AGM('procedure SetTimeout(Timeout: UInt32=0);', @SetTimeout);
//    AGM('procedure SetVar(Addr, value: UInt32); overload;', @SetVal);
//    AGM('procedure SetVar(param: string; value: UInt32); overload;', @SetVar);
//    AGM('function TestMem(Addr, size: UInt32): boolean ;', @TestMem);
//    AGM('procedure TestStart(s: string);', @TestStart);
//    AGM('procedure TestFinish(res: boolean);', @TestFinish);
//    AGM('procedure UKFOUT(Chan, value: UInt32);', @UKFOUT);
//    AGM('procedure UKFSetI(Chan, value: UInt32);', @UKFSetI);
//    AGM('procedure UKFSetU(Chan, value: UInt32);', @UKFSetU);
//    AGM('procedure ONOUT(value: UInt32);', @UKFONOUT);
//    AGM('procedure EndTest(AResult: boolean); overload;', @EndTest);
//    AGM('procedure EndTest(Msg: string); overload;', @EndTestMsg);
//    AGM('procedure EndTestErr(Msg: string=''''); overload;', @EndTestErr);
//    AGM('procedure MsgOut(Msg: string); ', @MsgOut);
//    AGM('procedure SetChipQuality(Quality: UInt32);', @SetChipQuality);
//
//    AGM('procedure Step(N: UInt32=0);', @Step);
//    AGM('procedure Msg(msg: string; Color: UInt64=$FFFFFFFF; vIsChecked:boolean=false);', @Msg);
//    AGM('procedure Log(msg: string);', @Log);
//    AGM('function FileCompare(AFile1, AFile2: string):boolean;', @FileCompare);
//    AGM('function ConnectUKF:boolean;', @ConnectUKF );
//    AGM('function StartMDB:boolean;', @StartMDB );
//    AGM('function StopMDB:boolean;', @StopMDB );
    //Compiler.addGlobalMethod('function GetVal(Addr: UInt32): UInt32 ; overload;', @GetVal, nil);

    InitializePascalScriptBasics(fCompiler, [psiTypeAlias]);
    ExposeGlobals(fCompiler);

    try
      T := GetTickCount64();
      if fCompiler.Compile() then
        begin
          //MCore.LogOut('RunScr TGOOD: Compiling Time: ' + IntToStr(GetTickCount64() - T) + 'ms.') ;
          ScriptResult:= TGOOD;
          //result:= TGOOD;
        end
      else
        begin
          //MCore.LogOut('Compiling failed', LUSER);
        end;
    except
      on E: Exception do
      begin
        ScriptResult:= TBAD;
        //MCore.LogOut('RunScr: TBAD', LUSER);
        if E.ClassType = lpException then
          begin
            if assigned(fOnCompileError) then

            with e as lpException do
              begin
                fOnCompileError(DocPos.Col, DocPos.Line, Error);
              end;

          end
        else
          begin
            //MCore.LogOut('Compilation error: "' + E.Message + '"', LUSER);
          end;

        Exit;
      end;
    end;
    if DoExec then
      try
        T := GetTickCount64();

        fCodeRunner:= TLapeCodeRunner.Create(fCompiler.Emitter)  ;
        try
          fCodeRunner.Run(0, 0);
        finally
          fCodeRunner.Free();
        end;
        //MCore.LogOut('Running Time: ' + IntToStr(GetTickCount64() - T) + 'ms.');
      except
        on E: Exception do
          begin
            //MCore.LogOut('RunScr TBad ошибка при выполнении скрипта: '+E.Message);
            ScriptResult:= TBad;
          end;

      end;

  finally

    result:= ScriptResult;
    if (fCompiler <> nil) then
      fCompiler.Free();

  end;
end;

procedure TSScript.Stop;
begin
  if fCodeRunner<>nil then
   fCodeRunner.Stop;
end;

end.
