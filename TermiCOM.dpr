program TermiCOM;

uses
  System.StartUpCopy,
  FMX.Forms,
  uTCmain in 'uTCmain.pas' {fmTermiCOM},
  ComPort in 'ComPort.pas',
  CircularBuffer in 'CircularBuffer.pas',
  Core.JsonSettings in 'Core\Core.JsonSettings.pas',
  Common.Utils in 'Common.Utils.pas',
  HexByteStr in 'HexByteStr.pas',
  ScriptExec in 'ScriptExec.pas',
  TestScript in 'TestScript\TestScript.pas',
  ScrHeaders in 'TestScript\ScrHeaders.pas',
  FMX.RichEdit.Style in 'lib\ColorMemo\FMX.RichEdit.Style.pas',
  FMX.StyledContextMenu in 'lib\ColorMemo\FMX.StyledContextMenu.pas',
  SpellChecker in 'lib\ColorMemo\SpellChecker.pas',
  Syntax.Code.BootLogDark in 'lib\ColorMemo\Syntax.Code.BootLogDark.pas',
  Syntax.Code in 'lib\ColorMemo\Syntax.Code.pas',
  Syntax.Code.Pascal in 'lib\ColorMemo\Syntax.Code.Pascal.pas',
  Syntax.Code.BootLogLight in 'lib\ColorMemo\Syntax.Code.BootLogLight.pas',
  COMPortsList in 'Core\COMPortsList.pas',
  Core.CommandHistory in 'Core\Core.CommandHistory.pas',
  Syntax.Code.Ansi in 'lib\ColorMemo\Syntax.Code.Ansi.pas',
  Core.FileManager in 'Core\Core.FileManager.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfmTermiCOM, fmTermiCOM);
  Application.Run;
end.
