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
, ScriptExec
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
    gbAutoanswer: TGroupBox;
    lbAutoanswer: TListBox;
    edAutoanswer: TEdit;
    ColorAnimation2: TColorAnimation;
    btAutoanswerDelete: TButton;
    Layout1: TLayout;
    btAutoanswerAdd: TButton;
    btAutoanswerUpdate: TButton;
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
    btSaveScript: TButton;
    procedure actCloseComPortExecute(Sender: TObject);
    procedure actDeleteHistoryItemExecute(Sender: TObject);
    procedure actOpenComPortExecute(Sender: TObject);
    procedure btAutoanswerDeleteClick(Sender: TObject);
    procedure btAutoanswerUpdateClick(Sender: TObject);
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
    procedure btAutoanswerAddClick(Sender: TObject);
    procedure btMacroDelClick(Sender: TObject);
    procedure btMacroAddClick(Sender: TObject);
    procedure btMacroUpdateClick(Sender: TObject);
    procedure cbSelectComPortPopup(Sender: TObject);
    procedure cbSendCharChange(Sender: TObject);
    procedure DropDownEditButton1Click(Sender: TObject);
    procedure edSendStrKeyUp(Sender: TObject; var Key: Word; var KeyChar: WideChar;
        Shift: TShiftState);
    procedure lbAutoanswerItemClick(const Sender: TCustomListBox; const Item:
        TListBoxItem);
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
  private
    ScriptTester: TSScript;
    fMemoUpdating: boolean;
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
    procedure RefreshAutoanswer;
    /////// FileManager
    procedure FileManagerDirectoryChanged(Sender: TObject; const APath: string);
    procedure FileManagerFileSelected(Sender: TObject; const AFileName: string);
    procedure FileManagerError(Sender: TObject; const AError: string);
    procedure Log(const S: string);
    procedure OnScriptError(ACol, ALine: cardinal; ErrMsg: string);
  public
    { Public declarations }
  end;

var
  fmTermiCOM: TfmTermiCOM;
  GComPort : TComPort;
  SS:TStringStream  ;
//  isChanged: boolean;
  Settings: TJsonSettings;
implementation

uses
  FMX.BehaviorManager;

{$R *.fmx}

procedure TfmTermiCOM.FileManagerDirectoryChanged(Sender: TObject;
  const APath: string);
begin
  lbStatus.Text := APath;
end;

procedure TfmTermiCOM.FileManagerError(Sender: TObject; const AError: string);
begin
  lbStatus.Text := ('Ошибка: ' + AError);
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
  i: integer;
  sComPort: string; //Порт при запуске программы
begin
  fMemoUpdating:= false;

  Memo1.ScrollAnimation := TBehaviorBoolean.True;
//   Setting the default syntax and fonts

  self.Caption:= 'TermiCOM '+FileVersion(Paramstr(0)) ;

  TabControl.TabIndex:=0;
  SS:=TStringStream.Create  ;

  CB:= TCircularBuffer.Create(1048576, 256);

//  isChanged:= false;

  TabItem2.Visible:= false;

  cbSelectComPort.Items.Text:= TComPort.GetPorts;
  cbSelectComPortClosePopup(self) ;

  Settings := TJsonSettings.Create(extractFilePath(ParamStr(0)) + 'settings.json');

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
      TRichEditStyled(mmScript.Presentation).ErrorLine := 10;
    end ;


  lbMacroButtons.Clear;

  cbBaud.Text:= Settings.GetValue('Baud', '115200');
  nbCharToSend.Value      := trunc(Settings.GetValue('CharToSend', 13));
  nbRepeatTime.Value      := trunc(Settings.GetValue('RepeatTime', 500));
  cbScroll.IsChecked      := Settings.GetValue('Scroll', true);
  cbHEX.IsChecked         := Settings.GetValue('HEX', true);
  cbActivScript.IsChecked := Settings.GetValue('ActivScript', true);

  cbSendEnt.IsChecked:= Settings.GetValue('SendEnt', true);
  var ScriptScale:=    Settings.GetValue('ScriptScale', 1.0);
  mmScript.Scale.X:= ScriptScale;
  mmScript.Scale.Y:= ScriptScale;

  sComPort:= Settings.GetValue('ComPort', '');
  if (sComPort<>'') and (cbSelectComPort.Items.IndexOf(sComPort)<>-1)  then
    cbSelectComPort.ItemIndex:= cbSelectComPort.Items.IndexOf(sComPort);


  FCommandHistory := TCommandHistory.Create(edSendStr, 1000);
  FCommandHistory.OnSendCommand := DoSendCommand;

  lbAutoanswer.Items.Clear;
  if TFile.Exists(extractFilePath(ParamStr(0)) + 'autoanswer.txt') then
  begin
    lbAutoanswer.Items.LoadFromFile(extractFilePath(ParamStr(0)) + 'autoanswer.txt');
  end;

  lbMacroButtons.Items.Clear;
  if TFile.Exists(extractFilePath(ParamStr(0)) + 'macros.txt') then
  begin
    lbMacroButtons.Items.LoadFromFile(extractFilePath(ParamStr(0)) + 'macros.txt');
  end;

  if TFile.Exists(extractFilePath(ParamStr(0)) + 'sendhistory.txt') then
  begin
    FCommandHistory.History.LoadFromFile(extractFilePath(ParamStr(0)) + 'sendhistory.txt');
    lbHistory.Items.Assign(FCommandHistory.History);
  end;

  if TFile.Exists(extractFilePath(ParamStr(0)) + 'autoanswerscript.txt') then
  begin
    mmScript.Lines.LoadFromFile(extractFilePath(ParamStr(0)) + 'autoanswerscript.txt');
  end;

  FM:=TFileManager.Create(lbBrowser, SendStr);

  FM.OnDirectoryChanged := FileManagerDirectoryChanged;
  FM.OnFileSelected := FileManagerFileSelected;
  FM.OnError := FileManagerError;

  ScriptTester:= TSScript.Create;
  ScriptTester.OnCompileError:=OnScriptError;
end;

procedure TfmTermiCOM.FormDestroy(Sender: TObject);
var
  i: integer;
begin
  ScriptTester.Free ;
  SS.Free ;
  CB.Free ;
   if assigned(GComPort) then
    begin
      tmUpdateCOMData.Enabled:= false;
      FreeAndNil(GComPort) ;
    end;


   Settings.SetValue('Baud', cbBaud.Text);
   Settings.SetValue('CharToSend', integer(trunc(nbCharToSend.Value)));
   Settings.SetValue('RepeatTime', integer(trunc(nbRepeatTime.Value)));
   Settings.SetValue('Scroll', cbScroll.IsChecked);
   Settings.SetValue('HEX', cbHEX.IsChecked);
   Settings.SetValue('SendEnt', cbSendEnt.IsChecked);
   Settings.SetValue('ActivScript', cbActivScript.IsChecked);

   Settings.SetValue('ComPort', cbSelectComPort.Text);

   Settings.SetValue('ColorMemo', cbColorMemo.IsChecked);
   Settings.SetValue('ScriptScale', mmScript.Scale.Y);

   Settings.Free ;
   lbAutoanswer.Items.SaveToFile(extractFilePath(ParamStr(0))      + 'autoanswer.txt') ;
   lbMacroButtons.Items.SaveToFile(extractFilePath(ParamStr(0))    + 'macros.txt') ;
   FCommandHistory.History.SaveToFile(extractFilePath(ParamStr(0)) + 'sendhistory.txt') ;
   FCommandHistory.Free;

   mmScript.Lines.SaveToFile(extractFilePath(ParamStr(0))      + 'autoanswerscript.txt')

end;

procedure TfmTermiCOM.DoSendCommand(Sender: TObject);
var
  cmd: string;
begin
  cmd := edSendStr.Text;
  if cmd.Trim = '' then Exit;

  // Добавляем команду в историю (автоматически перемещает повторные наверх)
  FCommandHistory.AddCommand(cmd);

  SendStr(edSendStr.Text);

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

procedure TfmTermiCOM.btAutoanswerDeleteClick(Sender: TObject);
begin
  if lbAutoanswer.ItemIndex=-1 then exit;
  lbAutoanswer.Items.Delete(lbAutoanswer.ItemIndex)  ;
  RefreshAutoanswer
end;

procedure TfmTermiCOM.btAutoanswerUpdateClick(Sender: TObject);
begin
  if lbAutoanswer.ItemIndex=-1 then exit;
  lbAutoanswer.ListItems[lbAutoanswer.ItemIndex].Text:=edAutoanswer.Text;
  RefreshAutoanswer
end;

procedure TfmTermiCOM.btAutoanswerAddClick(Sender: TObject);
begin
  var idx := lbAutoanswer.Items.Add(edAutoanswer.Text);
  lbAutoanswer.ListItems[idx].IsChecked:= true;
  RefreshAutoanswer;
end;

procedure TfmTermiCOM.btSendClick(Sender: TObject);
begin
  DoSendCommand(Sender);
end;

procedure TfmTermiCOM.btSendHexClick(Sender: TObject);
var
  arrBytes: array of Byte;
  i, vHexPos: Integer;
  sHexByte: string;
begin

GComPort.Write(HexStrToArray(edHexStr.Text));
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

procedure TfmTermiCOM.Log(const S: string);
begin
//  lbStatus.Text := s;
  memo1.Lines.Add(s)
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
    GComPort.Script := mmScript.Text;
    GComPort.ActiveScript:= cbActivScript.IsChecked;
    GComPort.ReadThread.SScript.OnCompileError:= OnScriptError;

    RefreshAutoanswer;

    tmUpdateCOMData.Enabled:= true;

    btOpenPort.Text:= 'Закрыть';
    lbStatus.Text:= 'Подключен ' + PortName+ ' На скорости '+ selectBaud.ToString;
  except
    on e: Exception do
//      memo1.Lines.Add(e.ToString)
      lbStatus.Text:= e.ToString;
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
var
  PortName: string;
  i: integer;
begin
  if cbSelectComPort.ItemIndex=-1 then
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
         on e: Exception do
           begin
             Memo1.Lines.Add(FileName+', Ошибка сохранения файла: '+  e.Message+#13);
           end;
      end;
    end;
end;

procedure TfmTermiCOM.btSaveScriptClick(Sender: TObject);
begin
  mmScript.Lines.SaveToFile(extractFilePath(ParamStr(0))      + 'autoanswerscript.txt')
end;

procedure TfmTermiCOM.btScriptApplyClick(Sender: TObject);
begin
  ScriptTester.Compile(mmScript.Text) ;

  if assigned(GComPort) then
    GComPort.Script := mmScript.Text;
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

procedure TfmTermiCOM.lbAutoanswerItemClick(const Sender: TCustomListBox; const
    Item: TListBoxItem);
begin
  edAutoanswer.Text := lbAutoanswer.ListItems[lbAutoanswer.ItemIndex].Text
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
begin
  if mmScript.Text = '' then exit;
  mmScript.Model.CaretPosition := TCaretPosition.Create(ALine - 1, ACol - 1);

  mmScript.SelectWord  ;
  mmScript.SetFocus;
//  Log('Compilation error: "' + ErrMsg + '"');
  Log('Ошибка скрипта: "' + ErrMsg + '"' );
end;

procedure TfmTermiCOM.RefreshAutoanswer;
begin
  if Assigned(GComPort) then
    begin
      GComPort.AutoAnswer.Clear;

      for var I := 0 to lbAutoanswer.Count-1 do
        begin
          if lbAutoanswer.ListItems[i].IsChecked then
            GComPort.AutoAnswer.Add(TAutoAnswer.Create(lbAutoanswer.Items.Names[i], lbAutoanswer.Items.ValueFromIndex[i])) ;
        end;
    end;
end;

function TfmTermiCOM.selectBaud: cardinal;
var
  BaudRate:cardinal;
begin
  result:= 115200;
  try
    result:=cbBaud.Text.ToInteger;
  except
    on e: Exception do
      lbStatus.Text:= 'Ошибка выбора скорости порта: '+cbBaud.Text;
  end;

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

procedure TfmTermiCOM.tmUpdateCOMDataTimer(Sender: TObject);
var
  Buffer: TBytes;
  BytesRead: Integer;
  txt: string;
  SB: TStringBuilder;
  SL: TStringList;
begin
  if fMemoUpdating then Exit;
  fMemoUpdating := True;
  try
    if GComPort.IsChanged then
    begin
      // Сбрасываем флаг сразу, чтобы не пропустить новые данные во время обработки
      GComPort.IsChanged := False;

      SB := TStringBuilder.Create;
      SL := TStringList.Create;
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
          memo1.Lines.BeginUpdate;
          try
            if memo1.Lines.Count = 0 then
              memo1.Lines.Add(SB.ToString)
            else
            begin
              // Склеиваем с последней строкой всего ОДИН раз вместо тысяч итераций
              SL.Text:= SB.ToString   ;
//              var LastLineIdx := memo1.Lines.Count - 1;
              for var i := 0 to SL.Count-1 do
              memo1.Lines.Add(SL.Strings[i]);
//              memo1.Lines[LastLineIdx] := memo1.Lines[LastLineIdx] + SB.ToString;
            end;

            // Автопрокрутка выполняется один раз после добавления всей пачки
            if cbScroll.IsChecked then
              memo1.GoToTextEnd;

            if memo1.Lines.Count > 5000 then // удерживаем не более 2000 строк в памяти
              while memo1.Lines.Count > 1500 do
                memo1.Lines.Delete(0);
          finally
            memo1.Lines.EndUpdate;
          end;
        end;

      finally
        SB.Free;
        SL.Free;
      end;
    end;
  finally
    fMemoUpdating := False;
  end;
end;
end.
