unit uTCmain;

////////////////////////////////////////////////////////////////////////////////
//                                                                            //
//  Программа TermiCOM                                                        //
//                                                                            //
//  Description: Предназначена для работы с ком портом                        //
//  Version:     1.0                                                          //
//  Date:        30-Авг-2025                                                  //
//  Author:      Асылгарев Сергей, serj.temp@mail.ru, @Serjone123             //
//                                                                            //
//  Copyright:   (c) 2025, Асылгарев Сергей                                   //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,

  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.Edit, FMX.ComboEdit, FMX.ListBox,
  FMX.Memo.Types, FMX.ScrollBox, FMX.Memo, FMX.StdCtrls
{$IFDEF MSWINDOWS}
,  Windows
{$ENDIF}
, ComPort, FMX.EditBox, FMX.NumberBox
, System.Diagnostics
, CircularBuffer
, Core.JsonSettings
, Core.FileManager
, Common.Utils
, System.IOUtils
, System.Rtti
, FMX.Menus
, FMX.Layouts
, FMX.TabControl
, FMX.Ani
, FMX.Objects
, FMX.RichEdit.Style
, fmx.filter.effects
, FMX.Utils
, COMPortsList
, HexByteStr
, Core.CommandHistory, System.Actions, FMX.ActnList
, ScriptExec, System.SyncObjs
  ;

type
  TfmTermiCOM = class(TForm)
    TabControl: TTabControl;
    tiTerminal: TTabItem;
    Memo1: TMemo;
    tmSendChar: TTimer;
    pmPorts: TPopupMenu;
    cbSendChar: TCheckBox;
    lySendPn: TLayout;
    ceSendStr: TComboEdit;
    tmUpdateCOMData: TTimer;
    cbSendEnt: TCheckBox;
    btClearBuffer: TButton;
    btOpenPort: TButton;
    cbSelectComPort: TComboBox;
    lyMacroButtons: TLayout;
    btM3: TButton;
    btM2: TButton;
    tiSettings: TTabItem;
    TabItem2: TTabItem;
    btSendHex: TButton;
    edHexStr: TEdit;
    tbMax: TTrackBar;
    tbMin: TTrackBar;
    ProgressBar1: TProgressBar;
    cbDataAsTxt: TCheckBox;
    cbShowProgress: TCheckBox;
    cbOutToLog: TCheckBox;
    Button3: TButton;
    cbNewLine: TCheckBox;
    cbProcessing: TCheckBox;
    Button2: TButton;
    btM4: TButton;
    btM7: TButton;
    btM6: TButton;
    btM5: TButton;
    btM1: TButton;
    gbMacross: TGroupBox;
    lbMacroSets: TListBox;
    edMacross: TEdit;
    ColorAnimation1: TColorAnimation;
    lbiM1: TListBoxItem;
    lbiM2: TListBoxItem;
    lbiM3: TListBoxItem;
    lbiM4: TListBoxItem;
    lbiM5: TListBoxItem;
    lbiM6: TListBoxItem;
    lbiM7: TListBoxItem;
    lbiM8: TListBoxItem;
    cbBaud: TComboEdit;
    gbBaud: TGroupBox;
    rb9600: TRadioButton;
    rb115200: TRadioButton;
    rbCustom: TRadioButton;
    nbCustomBaud: TNumberBox;
    StatusBar1: TStatusBar;
    lbStatus: TLabel;
    btM8: TButton;
    btM11: TButton;
    lyComSettings: TLayout;
    Rectangle1: TRectangle;
    rtbg1: TRectangle;
    Rectangle2: TRectangle;
    btM9: TButton;
    btM10: TButton;
    lbiM9: TListBoxItem;
    lbiM10: TListBoxItem;
    btM12: TButton;
    lbiM11: TListBoxItem;
    lbiM12: TListBoxItem;
    btSend: TButton;
    nbCharToSend: TNumberBox;
    lbEvery: TLabel;
    nbRepeatTime: TNumberBox;
    cbScroll: TCheckBox;
    cbHEX: TCheckBox;
    lyToolBar: TLayout;
    btSave: TButton;
    Rectangle3: TRectangle;
    OpenDialog: TOpenDialog;
    SaveDialog: TSaveDialog;
    tiAbout: TTabItem;
    Memo2: TMemo;
    tiScript: TTabItem;
    mmScript: TMemo;
    StyleBook1: TStyleBook;
    Label1: TLabel;
    cbColorMemo: TCheckBox;
    edSendStr: TEdit;
    DropDownEditButton1: TDropDownEditButton;
    puHistory: TPopup;
    lbHistory: TListBox;
    Panel1: TPanel;
    ListBoxItem1: TListBoxItem;
    ListBoxItem2: TListBoxItem;
    ActionList1: TActionList;
    actDeleteHistoryItem: TAction;
    Layout2: TLayout;
    lbMacroButtons: TListBox;
    ListBoxItem3: TListBoxItem;
    Layout3: TLayout;
    btMacroDel: TButton;
    btMacroAdd: TButton;
    btMacroUpdate: TButton;
    actCloseComPort: TAction;
    actOpenComPort: TAction;
    lbBrowser: TListBox;
    edComPort: TEdit;
    DropDownedComPortButton: TDropDownEditButton;
    puPortList: TPopup;
    Panel2: TPanel;
    lbPortList: TListBox;
    ListBoxItem4: TListBoxItem;
    ListBoxItem5: TListBoxItem;
    cbBrowser: TCheckBox;
    cbActivScript: TCheckBox;
    Layout4: TLayout;
    btScriptApply: TButton;
    cbScript: TComboBox;
    btSaveScript: TButton;
    Button1: TButton;
    procedure actCloseComPortExecute(Sender: TObject);
    procedure actDeleteHistoryItemExecute(Sender: TObject);
    procedure actOpenComPortExecute(Sender: TObject);
    procedure cbSelectComPortEnter(Sender: TObject);
    procedure btOpenPortClick(Sender: TObject);
    procedure cbSelectComPortClosePopup(Sender: TObject);
    procedure btSendClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure btClearBufferClick(Sender: TObject);
    procedure btCtrlCClick(Sender: TObject);
    procedure tbMinChange(Sender: TObject);
    procedure tbMaxChange(Sender: TObject);
    procedure btSendHexClick(Sender: TObject);
    procedure btM2Click(Sender: TObject);
    procedure btSaveClick(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure btMacroDelClick(Sender: TObject);
    procedure btMacroAddClick(Sender: TObject);
    procedure btMacroUpdateClick(Sender: TObject);
    procedure cbSelectComPortPopup(Sender: TObject);
    procedure cbSendCharChange(Sender: TObject);
    procedure DropDownEditButton1Click(Sender: TObject);
    procedure edSendStrKeyUp(Sender: TObject; var Key: Word; var KeyChar: WideChar;
        Shift: TShiftState);
    procedure lbHistoryItemClick(const Sender: TCustomListBox; const Item:
        TListBoxItem);
    procedure lbHistoryMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Single);
    procedure lbMacroButtonsItemClick(const Sender: TCustomListBox; const Item:
        TListBoxItem);
    procedure lbMacroButtonsMouseLeave(Sender: TObject);
    procedure lbMacroButtonsMouseMove(Sender: TObject; Shift: TShiftState; X, Y:
        Single);
    procedure lbMacroSetsItemClick(const Sender: TCustomListBox; const Item:
        TListBoxItem);
    procedure Memo1ChangeTracking(Sender: TObject);
    procedure Memo1KeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar;
        Shift: TShiftState);
    procedure Memo1MouseDown(Sender: TObject; Button: TMouseButton; Shift:
        TShiftState; X, Y: Single);
    procedure Memo1PresentationNameChoosing(Sender: TObject; var PresenterName:
        string);
    procedure tmSendCharTimer(Sender: TObject);
    procedure tmUpdateCOMDataTimer(Sender: TObject);
    procedure nbRepeatTimeChangeTracking(Sender: TObject);
    procedure tiSettingsClick(Sender: TObject);
    procedure DropDownedComPortButtonClick(Sender: TObject);
    procedure lbPortListItemClick(const Sender: TCustomListBox;
      const Item: TListBoxItem);
    procedure DropDownedComPortButtonMouseEnter(Sender: TObject);
    procedure cbBrowserChange(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure cbActivScriptChange(Sender: TObject);
    procedure btScriptApplyClick(Sender: TObject);
    procedure mmScriptPresentationNameChoosing(Sender: TObject;
      var PresenterName: string);
    procedure mmScriptMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; var Handled: Boolean);
    procedure btSaveScriptClick(Sender: TObject);
    procedure cbScriptChange(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure cbBaudKeyDown(Sender: TObject; var Key: Word;
      var KeyChar: WideChar; Shift: TShiftState);
  private
    ScriptTester: TSScript;
    fMemoUpdating: boolean;
    fDestroying: boolean;
    FLogLock: TCriticalSection;
    FPendingLogs: TStringList;
    FScriptFiles: TStringList;
    FCurrentScriptFile: string;
    FLoadingScript: Boolean;
    FM:TFileManager;
    FCommandHistory: TCommandHistory;
    procedure DoSendCommand(Sender: TObject);
    function selectBaud:cardinal;
    //procedure OnRead(Sender: TObject; ReadBytes: array of Byte);
    procedure OnReadEvent(Sender: TObject) ;
    procedure OnClose(APortName: string) ;
    procedure SendStr(strWrite: string);
    procedure SendBytes(Bytes: TBytes);
    procedure AddHistory(CB: TComboEdit; DoClear: boolean = true);
    /////// FileManager
    procedure FileManagerDirectoryChanged(Sender: TObject; const APath: string);
    procedure FileManagerFileSelected(Sender: TObject; const AFileName: string);
    procedure FileManagerError(Sender: TObject; const AError: string);
    procedure Log(const S: string);
    procedure ShowError(const AWhere: string; E: Exception);
    procedure DrainPendingLogs(AForce: Boolean = False);
    procedure OnScriptError(ACol, ALine: cardinal; ErrMsg: string);
    procedure RefreshScriptList;
    procedure InstallExampleScripts;
    procedure InitScriptSelection;
    procedure SaveCurrentScript;
    procedure ApplyScriptText;
  public
    { Public declarations }
  end;

var
  fmTermiCOM: TfmTermiCOM;
  GComPort : TComPort;
//  isChanged: boolean;
  Settings: TJsonSettings;
implementation

uses
  FMX.BehaviorManager;

{$R *.fmx}

const
  ScriptSubDir = 'Scripts';
  UserScriptFileName = 'autoanswerscript.pas';
  LegacyScriptFileName = 'autoanswerscript.txt';
  ExampleEchoFileName = 'Example_Echo.pas';
  ExampleTelemetryFileName = 'Example_Telemetry.pas';

  ExampleEchoScript =
    'program ExampleEcho;' + sLineBreak +
    '' + sLineBreak +
    '// Demo: echo and a simple command menu.' + sLineBreak +
    '// Commands: help, ping, echo TEXT, upper TEXT' + sLineBreak +
    '' + sLineBreak +
    'var' + sLineBreak +
    '  Cmd: string;' + sLineBreak +
    '' + sLineBreak +
    'begin' + sLineBreak +
    '  Cmd := LowerCase(Trim(InputData));' + sLineBreak +
    '' + sLineBreak +
    '  if (Cmd = ''help'') or (Cmd = ''?'') then' + sLineBreak +
    '    OutputData := ''Example Echo''#13#10 +' + sLineBreak +
    '      ''ping        - reply pong''#13#10 +' + sLineBreak +
    '      ''echo TEXT   - repeat TEXT''#13#10 +' + sLineBreak +
    '      ''upper TEXT  - uppercase TEXT''#13#10' + sLineBreak +
    '  else if Cmd = ''ping'' then' + sLineBreak +
    '    OutputData := ''pong''#13#10' + sLineBreak +
    '  else if Pos(''echo '', Cmd) = 1 then' + sLineBreak +
    '    OutputData := Copy(InputData, 6, Length(InputData) - 5) + #13#10' + sLineBreak +
    '  else if Pos(''upper '', Cmd) = 1 then' + sLineBreak +
    '    OutputData := UpperCase(Copy(InputData, 7, Length(InputData) - 6)) + #13#10' + sLineBreak +
    '  else' + sLineBreak +
    '    OutputData := ''Unknown command. Type help.''#13#10;' + sLineBreak +
    'end.' + sLineBreak;

  ExampleTelemetryScript =
    'program ExampleTelemetry;' + sLineBreak +
    '' + sLineBreak +
    '// Demo: a small telemetry device.' + sLineBreak +
    '// Commands: help, *IDN?, VOLT?, CURR?, TEMP?, CNT?, *ERR?' + sLineBreak +
    '' + sLineBreak +
    'var' + sLineBreak +
    '  S: string;' + sLineBreak +
    '  Counter: Integer;' + sLineBreak +
    '' + sLineBreak +
    'begin' + sLineBreak +
    '  S := UpperCase(Trim(InputData));' + sLineBreak +
    '' + sLineBreak +
    '  if (S = ''HELP'') or (S = ''?'') then' + sLineBreak +
    '    OutputData := ''Example Telemetry''#13#10 +' + sLineBreak +
    '      ''*IDN?   - identification''#13#10 +' + sLineBreak +
    '      ''VOLT?   - voltage, V''#13#10 +' + sLineBreak +
    '      ''CURR?   - current, A''#13#10 +' + sLineBreak +
    '      ''TEMP?   - temperature, C''#13#10 +' + sLineBreak +
    '      ''CNT?    - request counter''#13#10 +' + sLineBreak +
    '      ''*ERR?   - last error''#13#10' + sLineBreak +
    '  else if Pos(''*IDN?'', S) > 0 then' + sLineBreak +
    '    OutputData := ''TermiCOM,Example Telemetry,1.0,DEMO''#13#10' + sLineBreak +
    '  else if Pos(''VOLT?'', S) > 0 then' + sLineBreak +
    '    OutputData := ''12.34''#13#10' + sLineBreak +
    '  else if Pos(''CURR?'', S) > 0 then' + sLineBreak +
    '    OutputData := ''0.56''#13#10' + sLineBreak +
    '  else if Pos(''TEMP?'', S) > 0 then' + sLineBreak +
    '    OutputData := ''36.6''#13#10' + sLineBreak +
    '  else if Pos(''CNT?'', S) > 0 then' + sLineBreak +
    '  begin' + sLineBreak +
    '    Counter := Counter + 1;' + sLineBreak +
    '    OutputData := IntToStr(Counter) + #13#10;' + sLineBreak +
    '  end' + sLineBreak +
    '  else if Pos(''*ERR?'', S) > 0 then' + sLineBreak +
    '    OutputData := ''0,"No error"''#13#10' + sLineBreak +
    '  else' + sLineBreak +
    '    OutputData := ''ERROR: unknown command''#13#10;' + sLineBreak +
    'end.' + sLineBreak;

// Все пользовательские скрипты лежат в одной папке рядом с программой.
function ScriptPath(const AFileName: string): string;
begin
  Result := ScriptSubDir + PathDelim + AFileName;
end;

function ScriptDisplayName(const AFileName: string): string;
begin
  if SameText(AFileName, UserScriptFileName) then
    Result := 'Мой рабочий скрипт'
  else if SameText(AFileName, ExampleEchoFileName) then
    Result := 'Пример: эхо и меню'
  else if SameText(AFileName, ExampleTelemetryFileName) then
    Result := 'Пример: телеметрия'
  else
    Result := ChangeFileExt(ExtractFileName(AFileName), '');
end;

// Подпись источника ошибки: функция + класс исключения + сообщение.
function ErrorText(const AWhere: string; E: Exception): string;
begin
  if E = nil then
    Result := AWhere
  else
    Result := AWhere + ': ' + E.ToString;
end;

// Файлы программы всегда рядом с exe, но если каталог только для чтения
// (Program Files/UAC), сохраняем в домашнем каталоге пользователя.
function AppDataFileName(const AFileName: string): string;
var
  ExeDir, LocalDir, TestFile: string;
begin
  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  Result := ExeDir + AFileName;
  try
    ForceDirectories(ExtractFilePath(Result));
  except
    // каталог может быть недоступен — тогда fallback ниже
  end;

  TestFile := ExeDir + '.termicom_write_test';
  try
    TFile.WriteAllText(TestFile, '');
    TFile.Delete(TestFile);
    Exit;
  except
    // каталог недоступен для записи — пробуем домашний
  end;

  LocalDir := IncludeTrailingPathDelimiter(GetHomePath) + '.termicom' + PathDelim;
  try
    ForceDirectories(LocalDir);
  except
    // если и тут не получилось, SaveToFile просто ничего не сделает
  end;
  Result := LocalDir + AFileName;
end;

procedure SafeLoadStrings(AStrings: TStrings; const AFileName: string);
var
  FileName: string;
begin
  FileName := AppDataFileName(AFileName);
  if TFile.Exists(FileName) then
    try
      AStrings.LoadFromFile(FileName);
    except
      // повреждённый файл не должен мешать запуску
    end;
end;

procedure SafeSaveStrings(AStrings: TStrings; const AFileName: string);
var
  FileName: string;
begin
  FileName := AppDataFileName(AFileName);
  try
    ForceDirectories(ExtractFilePath(FileName));
    AStrings.SaveToFile(FileName);
  except
    // выходим без исключения даже при отсутствии прав
  end;
end;

function ScriptDirPath: string;
begin
  Result := IncludeTrailingPathDelimiter(AppDataFileName(ScriptSubDir));
end;

// Примеры устанавливаются только при отсутствии файла: пользовательские
// правки и созданные скрипты никогда не перезаписываются.
procedure SaveTextFileIfMissing(const AFileName, AText: string);
var
  Strings: TStringList;
begin
  if TFile.Exists(AppDataFileName(ScriptPath(AFileName))) then
    Exit;

  Strings := TStringList.Create;
  try
    Strings.Text := AText;
    SafeSaveStrings(Strings, ScriptPath(AFileName));
  finally
    Strings.Free;
  end;
end;

// Первый запуск после перехода на .pas: берём старый скрипт из .txt,
// сохраняем его в Scripts/ и оставляем исходный файл на месте.
procedure MigrateLegacyScript(AStrings: TStrings);
var
  NewName, OldName: string;
begin
  NewName := AppDataFileName(ScriptPath(UserScriptFileName));
  if not TFile.Exists(NewName) then
  begin
    OldName := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) +
      LegacyScriptFileName;
    if not TFile.Exists(OldName) then
      OldName := AppDataFileName(LegacyScriptFileName);

    if TFile.Exists(OldName) then
      try
        AStrings.LoadFromFile(OldName);
        SafeSaveStrings(AStrings, ScriptPath(UserScriptFileName));
        Exit;
      except
        // повреждённый старый файл не мешает запуску
      end;
  end;
  SafeLoadStrings(AStrings, ScriptPath(UserScriptFileName));
end;

procedure LoadScriptStrings(AStrings: TStrings; const AFileName: string);
begin
  AStrings.Clear;
  SafeLoadStrings(AStrings, ScriptPath(AFileName));
end;

procedure TfmTermiCOM.FileManagerDirectoryChanged(Sender: TObject;
  const APath: string);
begin
  lbStatus.Text := APath;
end;

procedure TfmTermiCOM.FileManagerError(Sender: TObject; const AError: string);
begin
  lbStatus.Text := 'TFileManager: ' + AError;
  Log(lbStatus.Text);
end;

procedure TfmTermiCOM.FileManagerFileSelected(Sender: TObject;
  const AFileName: string);
begin
  lbStatus.Text := ('Выбран файл: ' + AFileName);
end;

procedure TfmTermiCOM.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  actCloseComPortExecute(Sender) ;
end;

procedure TfmTermiCOM.FormCreate(Sender: TObject);
var
  sComPort: string; //Порт при запуске программы
begin
  fMemoUpdating:= false;
  fDestroying := False;
  FLogLock := TCriticalSection.Create;
  FPendingLogs := TStringList.Create;
  FScriptFiles := TStringList.Create;
  FCurrentScriptFile := '';
  FLoadingScript := False;

  Memo1.ScrollAnimation := TBehaviorBoolean.True;
//   Setting the default syntax and fonts

  self.Caption:= 'TermiCOM '+FileVersion(Paramstr(0)) ;

  TabControl.TabIndex:=0;

  CB:= TCircularBuffer.Create(1048576, 256);

//  isChanged:= false;

  TabItem2.Visible:= false;

  cbSelectComPort.Items.Text:= TComPort.GetPorts;
  cbSelectComPortClosePopup(self) ;

  Settings := TJsonSettings.Create(AppDataFileName('settings.json'));

  cbColorMemo.IsChecked := Settings.GetValue('ColorMemo', true);
//                                             and cbColorMemo.IsChecked
  if (Memo1.Presentation is TRichEditStyled)  then
    begin
      TRichEditStyled(Memo1.Presentation).SetCodeSyntaxName('bootlogdark', Memo1.Font, Memo1.FontColor);

      TRichEditStyled(Memo1.Presentation).ErrorLine := 10;
    end
  else
    begin
//      Memo1.StyledSettings:= [TStyledSetting.Style];
      Memo1.TextSettings.FontColor := TAlphaColorRec.Coral;
    end;

  if (mmScript.Presentation is TRichEditStyled)  then
    begin
      TRichEditStyled(mmScript.Presentation).SetCodeSyntaxName('pascal', mmScript.Font, mmScript.FontColor);
      // номер строки ошибки выставляется в OnScriptError
      TRichEditStyled(mmScript.Presentation).ShowError := True;
      TRichEditStyled(mmScript.Presentation).ErrorLine := 0;
    end ;


  lbMacroButtons.Clear;

  cbBaud.Text:= Settings.GetValue('Baud', '115200');
  nbCharToSend.Value      := trunc(Settings.GetValue('CharToSend', 13));
  nbRepeatTime.Value      := trunc(Settings.GetValue('RepeatTime', 500));
  cbScroll.IsChecked      := Settings.GetValue('Scroll', true);
  cbHEX.IsChecked         := Settings.GetValue('HEX', true);
  cbActivScript.IsChecked := Settings.GetValue('ActivScript', true);

  lyMacroButtons.visible := Settings.GetValue('ShowMacroButtons', true);

  cbSendEnt.IsChecked:= Settings.GetValue('SendEnt', true);
  var ScriptScale:=    Settings.GetValue('ScriptScale', 1.0);
  mmScript.Scale.X:= ScriptScale;
  mmScript.Scale.Y:= ScriptScale;

  sComPort:= Settings.GetValue('ComPort', '');
  if (sComPort<>'') and (cbSelectComPort.Items.IndexOf(sComPort)<>-1)  then
    cbSelectComPort.ItemIndex:= cbSelectComPort.Items.IndexOf(sComPort);


  FCommandHistory := TCommandHistory.Create(edSendStr, 1000);
  FCommandHistory.OnSendCommand := DoSendCommand;

  lbMacroButtons.Items.Clear;
  SafeLoadStrings(lbMacroButtons.Items, 'macros.txt');

  SafeLoadStrings(FCommandHistory.History, 'sendhistory.txt');
  lbHistory.Items.Assign(FCommandHistory.History);

  MigrateLegacyScript(mmScript.Lines);
  InstallExampleScripts;

  FM:=TFileManager.Create(lbBrowser, SendStr);

  FM.OnDirectoryChanged := FileManagerDirectoryChanged;
  FM.OnFileSelected := FileManagerFileSelected;
  FM.OnError := FileManagerError;

  ScriptTester:= TSScript.Create;
  ScriptTester.OnCompileError:=OnScriptError;

  InitScriptSelection;
end;

procedure TfmTermiCOM.FormDestroy(Sender: TObject);
begin
  fDestroying := True;
  tmUpdateCOMData.Enabled := False;

  // сначала останавливаем поток чтения и только потом освобождаем его буфер
  FreeAndNil(GComPort);
  // после остановки потока новые записи в лог уже невозможны
  DrainPendingLogs(True);

  SaveCurrentScript;
  SafeSaveStrings(lbMacroButtons.Items, 'macros.txt');
  SafeSaveStrings(FCommandHistory.History, 'sendhistory.txt');

  Settings.SetValue('Baud', cbBaud.Text);
  Settings.SetValue('CharToSend', integer(trunc(nbCharToSend.Value)));
  Settings.SetValue('RepeatTime', integer(trunc(nbRepeatTime.Value)));
  Settings.SetValue('Scroll', cbScroll.IsChecked);
  Settings.SetValue('HEX', cbHEX.IsChecked);
  Settings.SetValue('SendEnt', cbSendEnt.IsChecked);
  Settings.SetValue('ActivScript', cbActivScript.IsChecked);
  Settings.SetValue('ShowMacroButtons', lyMacroButtons.Visible);
  Settings.SetValue('ComPort', cbSelectComPort.Text);
  Settings.SetValue('ColorMemo', cbColorMemo.IsChecked);
  Settings.SetValue('ScriptScale', mmScript.Scale.Y);
  Settings.SetValue('ScriptFile', FCurrentScriptFile);
  FreeAndNil(Settings);

  FreeAndNil(FCommandHistory);
  FreeAndNil(FM);
  FreeAndNil(ScriptTester);
  FreeAndNil(FScriptFiles);
  FreeAndNil(CB);
  FreeAndNil(FPendingLogs);
  FreeAndNil(FLogLock);
end;

procedure TfmTermiCOM.InstallExampleScripts;
begin
  SaveTextFileIfMissing(ExampleEchoFileName, ExampleEchoScript);
  SaveTextFileIfMissing(ExampleTelemetryFileName, ExampleTelemetryScript);
end;

procedure TfmTermiCOM.RefreshScriptList;
var
  Dir, Path, Name, SortKey: string;
  Sorted: TStringList;
begin
  FScriptFiles.Clear;
  Dir := ScriptDirPath;
  try
    ForceDirectories(Dir);
  except
    // если папка недоступна, список просто останется пустым
  end;

  Sorted := TStringList.Create;
  try
    Sorted.Duplicates := dupIgnore;
    Sorted.Sorted := True;
    for Path in TDirectory.GetFiles(Dir, '*.pas') do
    begin
      Name := ExtractFileName(Path);
      if SameText(Name, UserScriptFileName) then
        SortKey := '0_' + Name
      else if SameText(Name, ExampleEchoFileName) then
        SortKey := '1_' + Name
      else if SameText(Name, ExampleTelemetryFileName) then
        SortKey := '2_' + Name
      else
        SortKey := '9_' + Name;
      Sorted.Add(SortKey);
    end;

    cbScript.Items.BeginUpdate;
    try
      cbScript.Items.Clear;
      for SortKey in Sorted do
      begin
        Name := Copy(SortKey, 3, MaxInt);
        FScriptFiles.Add(Name);
        cbScript.Items.Add(ScriptDisplayName(Name));
      end;
    finally
      cbScript.Items.EndUpdate;
    end;
  finally
    Sorted.Free;
  end;
end;

procedure TfmTermiCOM.InitScriptSelection;
var
  SavedFile: string;
  Index: Integer;
begin
  FLoadingScript := True;
  try
    RefreshScriptList;

    SavedFile := ExtractFileName(Settings.GetValue('ScriptFile', UserScriptFileName));
    Index := FScriptFiles.IndexOf(SavedFile);
    if Index < 0 then
      Index := FScriptFiles.IndexOf(UserScriptFileName);
    if (Index < 0) and (FScriptFiles.Count > 0) then
      Index := 0;

    if Index >= 0 then
    begin
      cbScript.ItemIndex := Index;
      FCurrentScriptFile := FScriptFiles[Index];
      LoadScriptStrings(mmScript.Lines, FCurrentScriptFile);
    end
    else
    begin
      cbScript.ItemIndex := -1;
      FCurrentScriptFile := '';
      mmScript.Lines.Clear;
    end;
    Settings.SetValue('ScriptFile', FCurrentScriptFile);
  finally
    FLoadingScript := False;
  end;
end;

procedure TfmTermiCOM.SaveCurrentScript;
begin
  if FCurrentScriptFile = '' then
    Exit;
  SafeSaveStrings(mmScript.Lines, ScriptPath(FCurrentScriptFile));
end;

procedure TfmTermiCOM.ApplyScriptText;
begin
  if ScriptTester = nil then
    Exit;

  if not ScriptTester.Compile(mmScript.Text) then
  begin
    lbStatus.Text := 'Скрипт не скомпилирован: ' +
      ScriptDisplayName(FCurrentScriptFile);
    Exit;
  end;

  if Assigned(GComPort) then
  begin
    // прервать текущий вызов обработчика, чтобы перекомпиляция не ждала
    if GComPort.ReadThread <> nil then
      GComPort.ReadThread.SScript.Stop;
    GComPort.Script := mmScript.Text;
  end;

  lbStatus.Text := 'Скрипт применён: ' + ScriptDisplayName(FCurrentScriptFile);
end;

procedure TfmTermiCOM.DoSendCommand(Sender: TObject);
var
  Cmd, Err: string;
  Bytes: TBytes;
  IsHex: Boolean;
begin
  Cmd := edSendStr.Text;
  if Cmd.Trim = '' then Exit;

  // Явный префикс или разделители означают HEX; plain "DEADBEEF" остаётся текстом.
  IsHex := LooksLikeHexInput(Cmd);
  if IsHex then
  begin
    if not TryParseHexBytes(Cmd, Bytes, Err) then
    begin
      lbStatus.Text := 'HEX: ' + Err;
      Log(lbStatus.Text);
      Exit;
    end;
    if cbSendEnt.IsChecked then
    begin
      SetLength(Bytes, Length(Bytes) + 1);
      Bytes[High(Bytes)] := 10;
    end;
  end;

  // Добавляем команду в историю (автоматически перемещает повторные наверх)
  FCommandHistory.AddCommand(Cmd);

  if IsHex then
  begin
    SendBytes(Bytes);
    lbStatus.Text := 'Отправлено ' + Length(Bytes).ToString + ' байт HEX';
  end
  else
    SendStr(Cmd);

  edSendStr.SetFocus;

  // Очищаем поле после отправки (опционально)
  edSendStr.Text := '';
  lbHistory.Items.Assign(FCommandHistory.History);
end;
procedure TfmTermiCOM.AddHistory(CB: TComboEdit; DoClear: boolean);
begin

  if CB.Text = EmptyStr then exit;

  if not CB.Items.Text.Contains(CB.Text)  then
  CB.Items.Add(CB.Text)  ;

  if DoClear then
    CB.Text:='';
end;

procedure TfmTermiCOM.btSendClick(Sender: TObject);
begin
  DoSendCommand(Sender);
end;

procedure TfmTermiCOM.btSendHexClick(Sender: TObject);
var
  Bytes: TBytes;
  Err: string;
begin
  if GComPort = nil then
  begin
    lbStatus.Text := 'Порт не открыт';
    Exit;
  end;

  if not TryParseHexBytes(edHexStr.Text, Bytes, Err) then
  begin
    lbStatus.Text := 'HEX: ' + Err;
    Log(lbStatus.Text);
    Exit;
  end;
  if Length(Bytes) = 0 then Exit;

  GComPort.Write(Bytes);
  lbStatus.Text := 'Отправлено ' + Length(Bytes).ToString + ' байт';
end;
procedure TfmTermiCOM.btClearBufferClick(Sender: TObject);
begin
  //SS.Clear;

  cb.Clear;
  memo1.Lines.Clear;
end;

procedure TfmTermiCOM.btCtrlCClick(Sender: TObject);
begin
  SendBytes([03]);
end;

procedure TfmTermiCOM.lbMacroSetsItemClick(const Sender: TCustomListBox; const
    Item: TListBoxItem);
begin
  edMacross.Text := lbMacroSets.ListItems[lbMacroSets.ItemIndex].Text
end;

procedure TfmTermiCOM.lbPortListItemClick(const Sender: TCustomListBox;
  const Item: TListBoxItem);
begin
  if TComPortHelper.Ports[Item.Index].IsBusy then exit;

  edComPort.Text:=  Item.Text;

  puPortList.IsOpen:= false;
end;

procedure TfmTermiCOM.DrainPendingLogs(AForce: Boolean);
var
  Logs: TArray<string>;
  I: Integer;
begin
  if (not AForce) and fDestroying then Exit;
  if FLogLock = nil then Exit;

  FLogLock.Enter;
  try
    if (FPendingLogs = nil) or (FPendingLogs.Count = 0) then Exit;
    SetLength(Logs, FPendingLogs.Count);
    for I := 0 to FPendingLogs.Count - 1 do
      Logs[I] := FPendingLogs[I];
    FPendingLogs.Clear;
  finally
    FLogLock.Leave;
  end;

  Memo1.Lines.BeginUpdate;
  try
    for I := 0 to High(Logs) do
      Memo1.Lines.Add(Logs[I]);
  finally
    Memo1.Lines.EndUpdate;
  end;
end;

procedure TfmTermiCOM.Log(const S: string);
var
  LogText: string;
begin
  LogText := S;
  if (FLogLock = nil) or (FPendingLogs = nil) then Exit;

  // Log вызывается и из потока чтения: туда можно только потокобезопасный буфер
  if TThread.CurrentThread.ThreadID = System.MainThreadID then
  begin
    DrainPendingLogs;
    if not fDestroying then
      Memo1.Lines.Add(LogText);
  end
  else
  begin
    FLogLock.Enter;
    try
      FPendingLogs.Add(LogText);
    finally
      FLogLock.Leave;
    end;
  end;
end;

procedure TfmTermiCOM.ShowError(const AWhere: string; E: Exception);
begin
  lbStatus.Text := ErrorText(AWhere, E);
  Log(lbStatus.Text);
end;

procedure TfmTermiCOM.actOpenComPortExecute(Sender: TObject);
var
  PortName: string;
begin
//  PortName:= GetSortedOnlyCOMPorts(cbSelectComPort.Items[cbSelectComPort.ItemIndex]).trim ;
  PortName:= edComPort.Text;
  try
    GComPort:=TComPort.Create(PortName, selectBaud) ;
    GComPort.OnRead := OnReadEvent;
    GComPort.OnClose:= OnClose;
    GComPort.OnLog  := log;
    GComPort.ReadThread.SScript.OnCompileError := OnScriptError;
    GComPort.Script := mmScript.Text;
    GComPort.ActiveScript:= cbActivScript.IsChecked;

    tmUpdateCOMData.Enabled:= true;

    btOpenPort.Text:= 'Закрыть';
    lbStatus.Text:= 'Подключен ' + PortName+ ' На скорости '+ selectBaud.ToString;
  except
    on E: Exception do
      ShowError('TfmTermiCOM.actOpenComPortExecute', E);
  end;
  //FM.Initialize;
end;

procedure TfmTermiCOM.actCloseComPortExecute(Sender: TObject);
begin
  tmUpdateCOMData.Enabled:= false;
  FreeAndNil(GComPort) ;
  btOpenPort.Text:= 'Открыть';
end;

procedure TfmTermiCOM.btOpenPortClick(Sender: TObject);
begin
  if edComPort.Text.Trim = '' then
    begin
      memo1.Lines.Add('Не выбран порт') ;
      exit;
    end;

  if assigned(GComPort) then
    begin
      //GComPort.Destroy;
      actCloseComPortExecute(Sender);
      exit;
    end;

   actOpenComPortExecute(Sender);
 // GComPort.

end;

procedure TfmTermiCOM.btM2Click(Sender: TObject);
var
  b: TButton;
begin
  b:= Sender as TButton;
  SendStr(b.Text);

end;

procedure TfmTermiCOM.btSaveClick(Sender: TObject);
var
  FileName: string;
begin
  if SaveDialog.Execute then
    begin
      FileName:= SaveDialog.FileName;
      try
        Memo1.Lines.SaveToFile(FileName) ;
        lbStatus.text := 'Сохранено: '+ FileName;
      except
        on E: Exception do
          ShowError('TfmTermiCOM.btSaveClick', E);
      end;
    end;
end;

procedure TfmTermiCOM.btSaveScriptClick(Sender: TObject);
begin
  SaveCurrentScript;
  lbStatus.Text := 'Скрипт сохранён: ' + ScriptDisplayName(FCurrentScriptFile);
end;

procedure TfmTermiCOM.btScriptApplyClick(Sender: TObject);
begin
  ApplyScriptText;
end;

procedure TfmTermiCOM.Button1Click(Sender: TObject);
begin
  lyMacroButtons.Visible := not lyMacroButtons.Visible;
end;

procedure TfmTermiCOM.Button2Click(Sender: TObject);
var
  SSt:TStringStream ;
  SW: TStopwatch;
begin
  SW:=TStopwatch.StartNew;
  SW.Reset;
  SW.Start;

  for var i := 0 to 61 do

  cb.WriteData(chr(random(60)+30)) ;
  cb.WriteData(sLineBreak) ;
  Memo1.Text:= cb.GetAsString  ;

  SW.Stop;
  Label1.Text := SW.Elapsed.TotalMilliseconds.ToString    ;

end;

procedure TfmTermiCOM.Button3Click(Sender: TObject);
var
  miPool  : TMenuItem ;
begin
  for var I := 0 to pmPorts.ItemsCount-1  do
    begin
      pmPorts.Items[0].Free ;
    end;
  for var s in TComPort.GetPorts.Split([sLineBreak])  do
  begin
    if s='' then continue;

    miPool := TMenuItem.Create(pmPorts)  ;
    miPool.Parent:= pmPorts;
    miPool.Text:=s ;
    //miPool.OnClick:= selectpool;
  end;
  //pmPorts.Popup(Screen.MousePos.x, Screen.MousePos.y) ;
  var x:= self.Left+ Button3.Position.X ;
  var y:= self.Top+ Button3.Position.y ;
  pmPorts.Popup(x, y) ;
end;

procedure TfmTermiCOM.cbActivScriptChange(Sender: TObject);
begin
  if assigned(GComPort) then
  GComPort.ActiveScript:= cbActivScript.IsChecked;
end;

procedure TfmTermiCOM.cbScriptChange(Sender: TObject);
var
  NewFile: string;
begin
  if FLoadingScript or (FScriptFiles = nil) or (cbScript.ItemIndex < 0) then
    Exit;

  NewFile := FScriptFiles[cbScript.ItemIndex];
  if SameText(NewFile, FCurrentScriptFile) then
    Exit;

  // не теряем правки в предыдущем скрипте при переключении
  SaveCurrentScript;
  FCurrentScriptFile := NewFile;
  LoadScriptStrings(mmScript.Lines, FCurrentScriptFile);
  Settings.SetValue('ScriptFile', FCurrentScriptFile);
  lbStatus.Text := 'Скрипт: ' + ScriptDisplayName(FCurrentScriptFile);
  ApplyScriptText;
end;

procedure TfmTermiCOM.cbBaudKeyDown(Sender: TObject; var Key: Word;
  var KeyChar: WideChar; Shift: TShiftState);
begin
   if not CharInSet(KeyChar, ['0'..'9']) then
    KeyChar := #0;
end;

procedure TfmTermiCOM.cbBrowserChange(Sender: TObject);
begin
  lbBrowser.Visible := cbBrowser.IsChecked;
  if cbBrowser.IsChecked then
    FM.Initialize;
end;

procedure TfmTermiCOM.cbSelectComPortClosePopup(Sender: TObject);
begin
  if (cbSelectComPort.ItemIndex=-1) and (cbSelectComPort.Count>0) then cbSelectComPort.ItemIndex:=0;

end;

procedure TfmTermiCOM.cbSelectComPortEnter(Sender: TObject);
begin
  cbSelectComPort.Clear;
end;

procedure TfmTermiCOM.cbSendCharChange(Sender: TObject);
begin
  tmSendChar.Enabled := cbSendChar.IsChecked
end;

procedure TfmTermiCOM.actDeleteHistoryItemExecute(Sender: TObject);
var
  LItem: TListBoxItem;
begin
  TFMXObjectHelper.FindNearestParentOfClass<TListBoxItem>((Sender as TControl), LItem)  ;
//  Label1.Text:= LItem.Index.ToString  ;

  FCommandHistory.History.Delete(LItem.Index)   ;
  lbHistory.Items.Assign(FCommandHistory.History);


//  puHistory.BeginUpdate;
  puHistory.IsOpen:=false;
  puHistory.IsOpen:=true;
//  puHistory.EndUpdate;
end;

procedure TfmTermiCOM.btMacroDelClick(Sender: TObject);
begin
  if lbMacroSets.ItemIndex=-1 then exit;
  lbMacroSets.Items.Delete(lbMacroSets.ItemIndex)  ;
  lbMacroButtons.Items.Assign(lbMacroSets.Items) ;
end;

procedure TfmTermiCOM.btMacroAddClick(Sender: TObject);
begin
  var idx := lbMacroSets.Items.Add(edMacross.Text);
  lbMacroSets.ListItems[idx].IsChecked:= true;
  lbMacroButtons.Items.Assign(lbMacroSets.Items) ;
end;

procedure TfmTermiCOM.btMacroUpdateClick(Sender: TObject);
begin
  if lbMacroSets.ItemIndex=-1 then exit;
  lbMacroSets.ListItems[lbMacroSets.ItemIndex].Text:=edMacross.Text;
  lbMacroButtons.Items.Assign(lbMacroSets.Items) ;
end;

procedure TfmTermiCOM.cbSelectComPortPopup(Sender: TObject);
begin
  actCloseComPortExecute(Sender)
end;

procedure TfmTermiCOM.DropDownEditButton1Click(Sender: TObject);
begin
  // Указываем элемент, относительно которого выравниваем попап
  puHistory.PlacementTarget := edSendStr;

  puHistory.Width:= edSendStr.Width;
  if lbHistory.Count>10 then
    puHistory.Height:= lbHistory.ItemHeight* 10
  else
    puHistory.Height:= lbHistory.ItemHeight* lbHistory.Count;

  //lbHistory.ItemIndex := lbHistory.Count-1;
  lbHistory.ScrollToItem(lbHistory.ListItems[lbHistory.Count - 1]);

  // Открываем попап (или переключаем его видимость)
  puHistory.IsOpen := not puHistory.IsOpen;
end;

procedure TfmTermiCOM.DropDownedComPortButtonClick(Sender: TObject);
begin
//  lbPortList.Assign(TComPortHelper.Ports) ;
  lbPortList.Items.Clear;
//  actCloseComPortExecute(Sender)  ;

  for var PortItem in TComPortHelper.Ports do
    begin
      var idx:=lbPortList.Items.Add(PortItem.PortName) ;
      var litem:= lbPortList.ListItems[idx];
      litem.ItemData.Detail := PortItem.DeviceName;
      case PortItem.IsBusy of
        true : LItem.StylesData['background.fill.Color']:= TAlphaColorRec.Brown;
        false: LItem.StylesData['background.fill.Color']:= TAlphaColorRec.Black;
      end;
    end;

  // Указываем элемент, относительно которого выравниваем попап
  puPortList.PlacementTarget := edComPort;


//  puPortList.Width:= edSendStr.Width;
  puPortList.Width:= 400;
  if lbPortList.Count>10 then
    puPortList.Height:= lbPortList.ItemHeight* 10
  else
    puPortList.Height:= lbPortList.ItemHeight* lbPortList.Count;

  //lbPortList.ItemIndex := lbPortList.Count-1;
  lbPortList.ScrollToItem(lbPortList.ListItems[lbPortList.Count - 1]);
  // Открываем попап (или переключаем его видимость)
  puPortList.IsOpen := not puPortList.IsOpen;
end;

procedure TfmTermiCOM.DropDownedComPortButtonMouseEnter(Sender: TObject);
begin
  TComPortHelper.Refresh;
end;

procedure TfmTermiCOM.lbHistoryItemClick(const Sender: TCustomListBox; const
    Item: TListBoxItem);
begin
  edSendStr.Text:= Item.Text;
  puHistory.IsOpen:= false;
end;

procedure TfmTermiCOM.lbHistoryMouseMove(Sender: TObject; Shift: TShiftState;
    X, Y: Single);
var
  LItem, MouseLItem: TListBoxItem;
begin
  MouseLItem := lbHistory.ItemByPoint(X, Y);
  for var i:=0 to lbHistory.Count-1 do
    begin
      LItem := lbHistory.ListItems[i] ;
      if LItem<>MouseLItem then
        begin
          if LItem.StyleLookup=  'listboxitembutton_style' then
            LItem.StyleLookup:=  ''  ;
          LItem.StylesData['text.TextSettings.FontColor']:= TAlphaColorRec.White ;
          LItem.StylesData['btedit.OnClick']  := TValue.From<TNotifyEvent>(actDeleteHistoryItemExecute);
        end
      else
      begin
        LItem.StyleLookup:= 'listboxitembutton_style';
        LItem.StylesData['text.TextSettings.FontColor']:= TAlphaColorRec.Aqua
      end;
    end;

  if (MouseLItem <> nil)  then
    begin
      lbHistory.ItemIndex := MouseLItem.Index;
    end;
    lbHistory.ApplyStyleLookup;
end;

procedure TfmTermiCOM.lbMacroButtonsItemClick(const Sender: TCustomListBox;
    const Item: TListBoxItem);
begin
  SendStr(Item.Text);
end;

procedure TfmTermiCOM.lbMacroButtonsMouseLeave(Sender: TObject);
var
  LItem: TListBoxItem;
begin
  lbStatus.Text:= '';
  lbMacroButtons.AllowDrag := false;
  for var i:=0 to lbMacroButtons.Count-1 do
    begin
      LItem := lbMacroButtons.ListItems[i] ;
      if LItem<>nil then
        begin
          LItem.StylesData['text.TextSettings.FontColor']:= TAlphaColorRec.White;
          LItem.StylesData['background.fill.Color']:= TAlphaColorRec.Dimgray;
        end;
    end;
  lbMacroButtons.ItemIndex:=-1;
end;

procedure TfmTermiCOM.lbMacroButtonsMouseMove(Sender: TObject; Shift:
    TShiftState; X, Y: Single);
var
  LItem, MouseLItem: TListBoxItem;
begin
  if ssCtrl in Shift then
    lbMacroButtons.AllowDrag:= true;

  MouseLItem := lbMacroButtons.ItemByPoint(X, Y);
  for var i:=0 to lbMacroButtons.Count-1 do
    begin
      LItem := lbMacroButtons.ListItems[i] ;
      if LItem<>MouseLItem then
        begin
          LItem.StylesData['text.TextSettings.FontColor']:= TAlphaColorRec.White;
          LItem.StylesData['background.fill.Color']:= TAlphaColorRec.Dimgray;
        end
      else
      begin
        LItem.StylesData['text.TextSettings.FontColor']:= TAlphaColorRec.Aqua;
        LItem.StylesData['background.fill.Color']:= TAlphaColorRec.Darkgray;
      end;
    end;

  if (MouseLItem <> nil)  then
    begin
      lbMacroButtons.ItemIndex := MouseLItem.Index;
      lbStatus.Text:= MouseLItem.Text;
    end;
    lbMacroButtons.ApplyStyleLookup;
end;

procedure TfmTermiCOM.Memo1ChangeTracking(Sender: TObject);
begin
   lbStatus.text:= format('x=%f, y= %f', [
   memo1.ViewportPosition.X,
   memo1.ViewportPosition.Y
                                         ]);
end;

procedure TfmTermiCOM.Memo1KeyDown(Sender: TObject; var Key: Word; var KeyChar:
    WideChar; Shift: TShiftState);
begin
//  ceSendStr.SetFocus;
//  ceSendStr.Text:= ceSendStr.Text+ KeyChar;
//  ceSendStr.GoToTextEnd;
end;

procedure TfmTermiCOM.Memo1MouseDown(Sender: TObject; Button: TMouseButton;
    Shift: TShiftState; X, Y: Single);
begin
  if Button=TMouseButton.mbMiddle then
    ceSendStr.Text:= ceSendStr.Text+ Memo1.SelText;
end;

procedure TfmTermiCOM.Memo1PresentationNameChoosing(Sender: TObject; var
    PresenterName: string);
begin
  PresenterName := 'RichEditStyled';
end;

procedure TfmTermiCOM.mmScriptMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; var Handled: Boolean);
var
  fSize:single;
begin
  if Shift=[ssCtrl] then
    case WheelDelta>0 of
      true :
        begin
          mmScript.Scale.X := mmScript.Scale.x+0.1  ;
          mmScript.Scale.Y := mmScript.Scale.Y+0.1  ;
        end;
      false:
        begin
          mmScript.Scale.X := mmScript.Scale.x-0.1  ;
          mmScript.Scale.Y := mmScript.Scale.Y-0.1  ;
        end;
    end

end;

procedure TfmTermiCOM.mmScriptPresentationNameChoosing(Sender: TObject;
  var PresenterName: string);
begin
  PresenterName := 'RichEditStyled';
end;

procedure TfmTermiCOM.nbRepeatTimeChangeTracking(Sender: TObject);
begin
  tmSendChar.Interval := trunc(nbRepeatTime.Value);
end;

procedure TfmTermiCOM.OnClose(APortName: string);
begin
  //memo1.Lines.Add(APortName +' порт закрыт') ;
  lbStatus.Text:= APortName +' порт закрыт'
end;

procedure TfmTermiCOM.OnReadEvent(Sender: TObject);
begin

end;

procedure TfmTermiCOM.OnScriptError(ACol, ALine: cardinal; ErrMsg: string);
var
  Line, Col: Integer;
  Styled: TRichEditStyled;
begin
  if mmScript.Text = '' then Exit;

  lbStatus.Text := 'Ошибка скрипта: ' + ErrMsg;
  Log(lbStatus.Text);

  // Lape отдаёт 1-based номера; 0 означает «неизвестно».
  if ALine = 0 then Exit;
  if mmScript.Presentation is TRichEditStyled then
  begin
    Styled := TRichEditStyled(mmScript.Presentation);
    Styled.ShowError := True;
    if ALine <= Cardinal(mmScript.Lines.Count) then
      Styled.ErrorLine := ALine;
  end;

  Line := Integer(ALine) - 1;
  Col := Integer(ACol) - 1;
  if Line < 0 then Exit;
  if Line >= mmScript.Lines.Count then
    Line := mmScript.Lines.Count - 1;
  if Col < 0 then Col := 0;

  // Не вызываем SetFocus: ошибка может прийти из потока чтения, пока
  // пользователь печатает в другом поле.
  mmScript.Model.CaretPosition := TCaretPosition.Create(Line, Col);
  mmScript.SelectWord;
end;
function TfmTermiCOM.selectBaud: cardinal;
var
  Baud: Integer;
begin
  Result := 115200;
  if TryStrToInt(cbBaud.Text.Trim, Baud) and (Baud > 0) then
    Result := Baud
  else
    lbStatus.Text := 'Ошибка выбора скорости порта: ' + cbBaud.Text;
end;

procedure TfmTermiCOM.SendBytes(Bytes: TBytes);
begin
  if assigned(GComPort) then GComPort.Write(Bytes);
end;

procedure TfmTermiCOM.SendStr(strWrite: string);
var
  arrBytes: array of Byte;
  i: Integer;
  SW: TStopwatch;
begin
  if assigned(GComPort) then
  begin
    var len:= Length(strWrite);
    SetLength(arrBytes, len);

    for i := Low(arrBytes) to High(arrBytes) do
      arrBytes[i] := Ord(strWrite[i + 1]);
    if cbSendEnt.IsChecked then arrBytes:=arrBytes+[10] ;
    GComPort.Write(arrBytes);
    arrBytes := nil;
  end;
end;

procedure TfmTermiCOM.tbMaxChange(Sender: TObject);
begin
  ProgressBar1.Max:= tbMax.Value;
end;

procedure TfmTermiCOM.tbMinChange(Sender: TObject);
begin
  ProgressBar1.Min:= tbMin.Value;
end;

procedure TfmTermiCOM.tiSettingsClick(Sender: TObject);
begin
  lbMacroSets.Items.Clear;
  lbMacroSets.Items.Assign(lbMacroButtons.Items)
end;

procedure TfmTermiCOM.tmSendCharTimer(Sender: TObject);
begin
  tmSendChar.Interval := trunc(nbRepeatTime.Value);
  SendStr(chr(trunc(nbCharToSend.Value)));
end;

function StripAnsiCodes(const S: string): string;
var
  i: Integer;
  InEscape: Boolean;
begin
  Result := '';
  InEscape := False;
  i := 1;
  while i <= Length(S) do
  begin
    if (S[i] = #27) and (i + 1 <= Length(S)) and (S[i+1] = '[') then
    begin
      InEscape := True;
      Inc(i, 2);
      while (i <= Length(S)) and not CharInSet(S[i], ['a'..'z', 'A'..'Z']) do
        Inc(i);
      if i <= Length(S) then
        Inc(i); // пропускаем завершающую букву (m)
      InEscape := False;
      Continue;
    end;
    if not InEscape then
      Result := Result + S[i];
    Inc(i);
  end;
end;

procedure TfmTermiCOM.edSendStrKeyUp(Sender: TObject; var Key: Word; var
    KeyChar: WideChar; Shift: TShiftState);
begin

  // Ctrl+C
  if (Shift = [ssCtrl]) and (Key=67) then SendBytes([03]);

  // Ctrl+X
  if (Shift = [ssCtrl]) and (Key=88) then SendBytes([$18]);
  // Ctrl+Z
  if (Shift = [ssCtrl]) and (Key=90) then SendBytes([$1A]);
  // Ctrl+V
  if (Shift = [ssCtrl]) and (Key=86) then SendBytes([$16]);
  // Ctrl+U
  if (Shift = [ssCtrl]) and (Key=85) then SendBytes([$15]);
end;

procedure ReplaceTextUsingModelByIndex(Memo: TMemo; AbsoluteIndex, LengthToReplace: Integer; const NewText: string);
var
  CaretPos: TCaretPosition;
begin
  // Конвертируем абсолютный индекс в структуру TCaretPosition
  CaretPos := Memo.Model.TextPosToPos(AbsoluteIndex);

  // Вызываем замену через модель
  Memo.Model.Replace(CaretPos, LengthToReplace, NewText);
end;

procedure AddTextWithoutLineBreak(Memo: TMemo; const AText: string);
var
  OldLen, newlen: Integer;
  FirstChar: Char;
  S: string;
  i: Integer;
begin
  // Если добавлять нечего – выходим
  if AText = '' then
    Exit;

  // Запоминаем длину текста до добавления
  OldLen := Length(Memo.Text);
  // Запоминаем первый символ добавляемого текста
  FirstChar := AText[1];

  // Добавляем через штатный Lines.Add (появится разделитель)
  Memo.Lines.Add(AText);

  // Работаем с копией текста для оптимизации
  //S := Memo.Text;

  // Начинаем проверку с символа, следующего за старым концом
  i := OldLen + 1;
  newlen:=  Length(Memo.Text);
  // Удаляем все символы, пока не встретим первый символ добавляемого текста
//  while i <= Length(Memo.Text) do
//  begin
//    if Memo.Text[i] = FirstChar then
//      Break;                // нашли начало нашего текста – стоп
//   // Delete(Memo.Text, i, 1);        // удаляем «лишний» символ (разделитель)
//    Memo.model.Replace().Lines.Text[i]:='';
//    // i не увеличиваем, т.к. следующий символ сместился на его место
//  end;
   ReplaceTextUsingModelByIndex(memo, OldLen,2, '  ');
  // Применяем изменения
  //Memo.Text := S;
end;
//procedure TfmTermiCOM.tmUpdateCOMDataTimer(Sender: TObject);
//var
//  Buffer: TBytes;
//  BytesRead: Integer;
//  txt: string;
//  SB: TStringBuilder;
//  SL: TStringList;
//begin
//  if fMemoUpdating then Exit;
//  fMemoUpdating := True;
//  try
//    if GComPort.IsChanged then
//    begin
//      // Сбрасываем флаг сразу, чтобы не пропустить новые данные во время обработки
//      // счётчик сбрасывается внутри GetIsChanged
//
//      SB := TStringBuilder.Create;
//      SL := TStringList.Create;
//      try
//        // Выделяем память под буфер один раз ДО цикла
//        SetLength(Buffer, 4096);
//
//        while True do
//        begin
//          // Передаем буфер. Read не уменьшит его физический размер,
//          // он вернет реальное количество байт в BytesRead
//          BytesRead := CB.Read(Buffer, Length(Buffer));
//          if BytesRead = 0 then Break;
//
//          // Конвертируем только реально прочитанный кусок данных,
//          // не трогая «хвост» массива Buffer
//          if cbHEX.IsChecked then
//            txt := BytesToHexStr(Copy(Buffer, 0, BytesRead))
//          else
//            txt := TEncoding.ANSI.GetString(Buffer, 0, BytesRead);
//
//          txt := StripAnsiCodes(txt);
//
//          if not FM.HandleReceivedData(txt) then
//          begin
//            // Накапливаем текст в памяти, это невероятно быстро
//            SB.Append(txt);
//          end;
//        end;
//
//        // Если что-то накопилось для вывода в Memo
//        if SB.Length > 0 then
//        begin
//          memo1.Lines.BeginUpdate;
//          try
//            if memo1.Lines.Count = 0 then
//              memo1.Lines.Add(SB.ToString)
//            else
//            begin
//              // Склеиваем с последней строкой всего ОДИН раз вместо тысяч итераций
//              SL.Text:= SB.ToString   ;
////              var LastLineIdx := memo1.Lines.Count - 1;
//              for var i := 0 to SL.Count-1 do
//                begin
//                  if i=0 then
//                    memo1.Lines.Strings[memo1.Lines.Count-1]:= memo1.Lines.Strings[memo1.Lines.Count-1]+ SL.Strings[i]
//                  else
//                    memo1.Lines.Add(SL.Strings[i])
//                  ;
//                end;
// //            AddTextWithoutLineBreak(memo1, SL.Strings[i])
////              memo1.Lines[LastLineIdx] := memo1.Lines[LastLineIdx] + SB.ToString;
//            end;
//
//            // Автопрокрутка выполняется один раз после добавления всей пачки
//            if cbScroll.IsChecked then
//              memo1.GoToTextEnd;
//
//            if memo1.Lines.Count > 3000 then // удерживаем не более 3000 строк в памяти
//              while memo1.Lines.Count > 2500 do
//                memo1.Lines.Delete(0);
//          finally
//            memo1.Lines.EndUpdate;
//          end;
//        end;
//
//      finally
//        SB.Free;
//        SL.Free;
//      end;
//    end;
//  finally
//    fMemoUpdating := False;
//  end;
//end;
procedure TfmTermiCOM.tmUpdateCOMDataTimer(Sender: TObject);
var
  Buffer: TBytes;
  BytesRead: Integer;
  txt: string;
  SB: TStringBuilder;
  RawText: string;
  Parts: TArray<string>;
  i, LastLineIdx: Integer;
begin
  if fMemoUpdating then Exit;
  fMemoUpdating := True;
  try
    DrainPendingLogs;
    if (GComPort = nil) or (not GComPort.IsChanged) then Exit;
    // счётчик пакетов уже сброшен внутри GComPort.GetIsChanged

    SB := TStringBuilder.Create;
      try
        // Выделяем память под буфер один раз ДО цикла
        SetLength(Buffer, 4096);

        while True do
        begin
          // Передаем буфер. Read не уменьшит его физический размер,
          // он вернет реальное количество байт в BytesRead
          BytesRead := CB.Read(Buffer, Length(Buffer));
          if BytesRead = 0 then Break;

          // Конвертируем только реально прочитанный кусок данных,
          // не трогая «хвост» массива Buffer
          if cbHEX.IsChecked then
            txt := BytesToHexStr(Copy(Buffer, 0, BytesRead))
          else
            txt := TEncoding.ANSI.GetString(Buffer, 0, BytesRead);

          txt := StripAnsiCodes(txt);

          if not FM.HandleReceivedData(txt) then
          begin
            // Накапливаем текст в памяти, это невероятно быстро
            SB.Append(txt);
          end;
        end;

        // Если что-то накопилось для вывода в Memo
        if SB.Length > 0 then
        begin
          // 1. Нормализуем переносы строк: сначала CRLF -> LF, затем CR -> LF.
          // Это гарантирует корректное разбиение на строки при любых вариантах переноса (0D 0A, 0A или 0D).
          RawText := SB.ToString;
          RawText := RawText.Replace(#13#10, #10).Replace(#13, #10);

          // 2. Разбиваем текст на части по символу LF (#10)
          Parts := RawText.Split([#10]);

          memo1.Lines.BeginUpdate;
          try
            if memo1.Lines.Count = 0 then
            begin
              for i := 0 to High(Parts) do
                memo1.Lines.Add(Parts[i]);
            end
            else
            begin
              LastLineIdx := memo1.Lines.Count - 1;
              for i := 0 to High(Parts) do
              begin
                if i = 0 then
                  // Добавляем к последней существующей строке (продолжаем её)
                  memo1.Lines[LastLineIdx] := memo1.Lines[LastLineIdx] + Parts[i]
                else
                  // Все последующие части добавляем как новые строки
                  memo1.Lines.Add(Parts[i]);
              end;
            end;

            // Автопрокрутка выполняется один раз после добавления всей пачки
            if cbScroll.IsChecked then
              memo1.GoToTextEnd;

            if memo1.Lines.Count > 3000 then // удерживаем не более 3000 строк в памяти
              while memo1.Lines.Count > 2500 do
                memo1.Lines.Delete(0);
          finally
            memo1.Lines.EndUpdate;
          end;
        end;

    finally
      SB.Free;
      // SL.Free; // Удалено, так как TStringList больше не используется
    end;
  finally
    fMemoUpdating := False;
  end;
end;
end.
