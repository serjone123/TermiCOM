unit Core.FileManager;

interface

uses
  System.SysUtils, System.Classes, System.RegularExpressions,
  FMX.ListBox, FMX.Types, FMX.Controls, FMX.Forms,
  System.Types;

type
  TFileItem = class
  public
    Name: string;
    IsDirectory: Boolean;
    Size: Int64;               // ������, ��� ��������� ����� 0 (������� ������������)
    Date: string;
    Permissions: string;
    constructor Create(const AName: string; AIsDir: Boolean; ASize: Int64;
      const ADate, APerms: string);
  end;

  TFileManagerEvent = procedure(Sender: TObject; const APath: string) of object;
  TFileManagerFileEvent = procedure(Sender: TObject; const AFileName: string) of object;
  TFileManagerErrorEvent = procedure(Sender: TObject; const AError: string) of object;

  TFileManager = class
  private
    FListBox: TListBox;
    FSendProc: TProc<string>;
    FCurrentPath: string;
    FBuffer: string;
    FTimer: TTimer;
    FLastReceived: TDateTime;
    FWaitingForResponse: Boolean;
    FOnDirectoryChanged: TFileManagerEvent;
    FOnFileSelected: TFileManagerFileEvent;
    FOnError: TFileManagerErrorEvent;
    FPrevListBoxDblClick: TNotifyEvent;
    FRegex: TRegEx; // TRegEx в этой RTL — управляемая record, Free не требуется

    procedure ClearFileItems;
    procedure SendCommand(const ACmd: string);
    procedure ProcessBuffer;
    procedure ParseAndPopulateList(const AOutput: string);
    procedure TimerHandler(Sender: TObject);
    procedure ListBoxDblClickHandler(Sender: TObject);
    procedure UpdateUI;
    function NormalizePath(const APath: string): string;
  public
    constructor Create(AListBox: TListBox; ASendProc: TProc<string>);
    destructor Destroy; override;

    procedure Initialize;
    procedure NavigateTo(const APath: string);
    procedure GoBack;
    procedure Refresh;

    // ���������� True, ���� ������ ���� ���������� (�������� ����� �� ls)
    function HandleReceivedData(const AData: string): Boolean;

    property CurrentPath: string read FCurrentPath;
    property OnDirectoryChanged: TFileManagerEvent read FOnDirectoryChanged write FOnDirectoryChanged;
    property OnFileSelected: TFileManagerFileEvent read FOnFileSelected write FOnFileSelected;
    property OnError: TFileManagerErrorEvent read FOnError write FOnError;
  end;

implementation

{ TFileItem }

constructor TFileItem.Create(const AName: string; AIsDir: Boolean; ASize: Int64;
  const ADate, APerms: string);
begin
  Name := AName;
  IsDirectory := AIsDir;
  Size := ASize;
  Date := ADate;
  Permissions := APerms;
end;

{ TFileManager }

constructor TFileManager.Create(AListBox: TListBox; ASendProc: TProc<string>);
begin
  inherited Create;
  FListBox := AListBox;
  FSendProc := ASendProc;
  FCurrentPath := '/';
  FBuffer := '';
  FWaitingForResponse := False;

  FTimer := TTimer.Create(nil);
  FTimer.Interval := 200;
  FTimer.Enabled := False;
  FTimer.OnTimer := TimerHandler;

  FRegex := TRegEx.Create('^([\-dlcbps])([rwx\-]{9})\s+(\d+)\s+(\S+)\s+(\S+)\s+([\d,]+)\s+(\w{3}\s+\d{1,2}\s+(?:\d{4}|\d{1,2}:\d{2}))\s+(.+)$');

  if FListBox <> nil then
  begin
    FPrevListBoxDblClick := FListBox.OnDblClick;
    FListBox.OnDblClick := ListBoxDblClickHandler;
  end;
end;

destructor TFileManager.Destroy;
begin
  if FListBox <> nil then
    FListBox.OnDblClick := FPrevListBoxDblClick;
  ClearFileItems;
  FTimer.Free;
  inherited;
end;

procedure TFileManager.ClearFileItems;
var
  I: Integer;
  Obj: TObject;
begin
  if FListBox = nil then Exit;
  for I := 0 to FListBox.Items.Count - 1 do
  begin
    Obj := FListBox.Items.Objects[I];
    if Obj is TFileItem then
      Obj.Free;
  end;
  FListBox.Clear;
end;

// ������������ ���� (�������� . � ..)
function TFileManager.NormalizePath(const APath: string): string;
var
  Parts: TArray<string>;
  ResultParts: TArray<string>;
  S: string;
begin
  Parts := APath.Split(['/'], TStringSplitOptions.ExcludeEmpty);
  ResultParts := [];
  for S in Parts do
  begin
    if S = '..' then
    begin
      if Length(ResultParts) > 0 then
        SetLength(ResultParts, Length(ResultParts) - 1);
    end
    else if S <> '.' then
    begin
      SetLength(ResultParts, Length(ResultParts) + 1);
      ResultParts[High(ResultParts)] := S;
    end;
  end;
  Result := '/' + string.Join('/', ResultParts);
  if Result = '' then Result := '/';
end;

procedure TFileManager.Initialize;
begin
  FCurrentPath := '/';
  SendCommand('ls -la /');
end;

procedure TFileManager.NavigateTo(const APath: string);
var
  Normalized: string;
begin
  if APath = '' then Exit;
  Normalized := NormalizePath(APath);
  if Normalized = '' then Normalized := '/';
  FCurrentPath := Normalized;
  SendCommand('ls -la ' + FCurrentPath);
end;

procedure TFileManager.GoBack;
var
  ParentPath: string;
begin
  if FCurrentPath = '/' then Exit;
  ParentPath := ExtractFilePath(FCurrentPath);
  if ParentPath = '' then ParentPath := '/';
  NavigateTo(ParentPath);
end;

procedure TFileManager.Refresh;
begin
  SendCommand('ls -la ' + FCurrentPath);
end;

procedure TFileManager.SendCommand(const ACmd: string);
begin
  if not Assigned(FSendProc) then
  begin
    if Assigned(FOnError) then FOnError(Self, 'TFileManager.SendCommand: ' + '������� �������� �� ���������');
    Exit;
  end;
  FBuffer := '';
  FWaitingForResponse := True;
  FTimer.Enabled := False;
  FSendProc(ACmd + #10);
  FLastReceived := Now;
  FTimer.Enabled := True;
end;

function TFileManager.HandleReceivedData(const AData: string): Boolean;
begin
  Result := FWaitingForResponse;
  if not Result then Exit; // ���������� ������
  FBuffer := FBuffer + AData;
  FLastReceived := Now;
  FTimer.Enabled := False;
  FTimer.Enabled := True;
end;

procedure TFileManager.TimerHandler(Sender: TObject);
begin
  FTimer.Enabled := False;
  if (FBuffer <> '') and FWaitingForResponse then
    ProcessBuffer
  else
    FWaitingForResponse := False;
end;

procedure TFileManager.ProcessBuffer;
begin
  if FBuffer = '' then Exit;
  try
    ParseAndPopulateList(FBuffer);
  except
    on E: Exception do
      if Assigned(FOnError) then
        FOnError(Self, 'TFileManager.ProcessBuffer: ' + '������ ��������: ' + E.Message);
  end;
  FBuffer := '';
  FWaitingForResponse := False;
  FTimer.Enabled := False;
end;

procedure TFileManager.ParseAndPopulateList(const AOutput: string);
var
  Lines: TArray<string>;
  Line: string;
  Match: TMatch;
  Item: TFileItem;
  DirFlag: Char;
  SizeStr: string;
  SizeVal: Int64;
begin
  ClearFileItems;
  // ����������� ���������� ���������:
  // ��� (������� l,c,b,p,s), �����, ������, ��������, ������, ������ (� �������), ����, ���
  Lines := AOutput.Split([#10, #13], TStringSplitOptions.ExcludeEmpty);
  for Line in Lines do
  begin
    if Line.StartsWith('total ') then Continue;
    Match := FRegex.Match(Line);
    if Match.Success then
    begin
      DirFlag := Match.Groups[1].Value[1];
      SizeStr := Match.Groups[6].Value;
      SizeStr := StringReplace(SizeStr, ',', '', [rfReplaceAll]); // ������� �������
      SizeVal := StrToInt64Def(SizeStr, 0);

      Item := TFileItem.Create(
        Match.Groups[8].Value,             // ��� (������� ->)
        DirFlag = 'd',
        SizeVal,
        Match.Groups[7].Value,
        Match.Groups[1].Value + Match.Groups[2].Value
      );
      FListBox.Items.AddObject(Item.Name, Item);
    end;
  end;
  UpdateUI;
  if Assigned(FOnDirectoryChanged) then
    FOnDirectoryChanged(Self, FCurrentPath);
end;

procedure TFileManager.UpdateUI;
begin
  // ����� ����� �������� ������� ��������� ����� �������, �� ������ �� ������
end;

procedure TFileManager.ListBoxDblClickHandler(Sender: TObject);
var
  Item: TFileItem;
  NewPath: string;
begin
  if FListBox.ItemIndex < 0 then Exit;
  Item := TFileItem(FListBox.Items.Objects[FListBox.ItemIndex]);
  if Item = nil then Exit;

  if Item.IsDirectory then
  begin
    if Item.Name = '..' then
      GoBack
    else if Item.Name = '.' then
      Refresh
    else
    begin
      if FCurrentPath.EndsWith('/') then
        NewPath := FCurrentPath + Item.Name
      else
        NewPath := FCurrentPath + '/' + Item.Name;
      NavigateTo(NewPath);
    end;
  end
  else
  begin
    if Assigned(FOnFileSelected) then
      FOnFileSelected(Self, Item.Name);
  end;
end;

end.
