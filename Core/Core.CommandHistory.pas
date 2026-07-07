unit Core.CommandHistory;

interface

uses
  System.Classes, System.SysUtils, System.UITypes,
  FMX.Edit, FMX.Types, FMX.Controls;

type
  TCommandHistory = class
  private
    FHistory: TStringList;
    FIndex: Integer;                 // -1 = вне истории
    FEdit: TEdit;
    FEditTextBefore: string;          // текст до начала навигации
    FNavigating: Boolean;             // защита от рекурсии
    FMaxCount: Integer;               // 0 = без ограничений
    FOnSendCommand: TNotifyEvent;     // вызываетс€ при Enter

    procedure SetEditText(const Value: string);
    procedure ResetNavigation;
    procedure DoSendCommand;

    // ќбработчики событий TEdit
    procedure EditKeyDown(Sender: TObject; var Key: Word; var KeyChar: Char; Shift: TShiftState);
    procedure EditChange(Sender: TObject);
    function GetCount: Integer;

  public
    constructor Create(AEdit: TEdit; AMaxCount: Integer = 0);
    destructor Destroy; override;

    // ƒобавление команды в историю
    procedure AddCommand(const ACommand: string);

    // Ќавигаци€ (исправлено)
    procedure NavigateUp;    // вверх Ц к более старым
    procedure NavigateDown;  // вниз Ц к более новым, выход

    // ќчистка истории
    procedure Clear;

    // «агрузка/сохранение
    procedure LoadFromStrings(const AStrings: TStrings);
    procedure SaveToStrings(AStrings: TStrings);

    // —войства
    property Count: Integer read GetCount;
    property OnSendCommand: TNotifyEvent read FOnSendCommand write FOnSendCommand;

    function GetCommand(Index: Integer): string;
    function IsNavigating: Boolean;

    property History: TStringList read FHistory;
  end;

implementation

{ TCommandHistory }

constructor TCommandHistory.Create(AEdit: TEdit; AMaxCount: Integer = 0);
begin
  inherited Create;
  FEdit := AEdit;
  FMaxCount := AMaxCount;
  FHistory := TStringList.Create;
  FIndex := -1;
  FNavigating := False;
  FEditTextBefore := '';

  if Assigned(FEdit) then
  begin
    FEdit.OnKeyDown := EditKeyDown;
    FEdit.OnChange := EditChange;
  end;
end;

destructor TCommandHistory.Destroy;
begin
  if Assigned(FEdit) then
  begin
    FEdit.OnKeyDown := nil;
    FEdit.OnChange := nil;
  end;
  FHistory.Free;
  inherited;
end;

procedure TCommandHistory.AddCommand(const ACommand: string);
var
  idx: Integer;
begin
  if ACommand.Trim = '' then Exit;

  idx := FHistory.IndexOf(ACommand);
  if idx <> -1 then
    FHistory.Delete(idx);

  FHistory.Add(ACommand);

  if (FMaxCount > 0) and (FHistory.Count > FMaxCount) then
    FHistory.Delete(0);

  ResetNavigation;
end;

// »справленный метод: вверх Ц показываем последнюю команду, затем более старые
procedure TCommandHistory.NavigateUp;
begin
  if FHistory.Count = 0 then Exit;

  if FIndex = -1 then
  begin
    // Ќачинаем навигацию: запоминаем текущий текст, переходим к последней команде
    FEditTextBefore := FEdit.Text;
    FIndex := FHistory.Count - 1;
  end
  else if FIndex > 0 then
    Dec(FIndex) // двигаемс€ к более старым
  else
    Exit; // уже на самой старой

  SetEditText(FHistory[FIndex]);
end;

// »справленный метод: вниз Ц двигаемс€ к более новым, при достижении первой команды выходим
procedure TCommandHistory.NavigateDown;
begin
  if FHistory.Count = 0 then Exit;
  if FIndex = -1 then Exit; // уже вне истории

  // ≈сли достигли самой новой команды Ц выходим из истории
  if FIndex = FHistory.Count - 1 then
  begin
    FIndex := -1;
    SetEditText(FEditTextBefore);
  end
  else
  begin
    Inc(FIndex);              // переходим к более новой команде
    SetEditText(FHistory[FIndex]);
  end;
end;

procedure TCommandHistory.ResetNavigation;
begin
  FIndex := -1;
  FEditTextBefore := FEdit.Text;
end;

procedure TCommandHistory.Clear;
begin
  FHistory.Clear;
  ResetNavigation;
end;

procedure TCommandHistory.LoadFromStrings(const AStrings: TStrings);
begin
  FHistory.Assign(AStrings);
  ResetNavigation;
end;

procedure TCommandHistory.SaveToStrings(AStrings: TStrings);
begin
  AStrings.Assign(FHistory);
end;

function TCommandHistory.GetCommand(Index: Integer): string;
begin
  if (Index >= 0) and (Index < FHistory.Count) then
    Result := FHistory[Index]
  else
    Result := '';
end;

function TCommandHistory.GetCount: Integer;
begin
  result := FHistory.Count
end;

function TCommandHistory.IsNavigating: Boolean;
begin
  Result := FNavigating;
end;

procedure TCommandHistory.SetEditText(const Value: string);
begin
  FNavigating := True;
  try
    FEdit.Text := Value;
    FEdit.SelStart := Length(Value);
  finally
    FNavigating := False;
  end;
end;

procedure TCommandHistory.DoSendCommand;
begin
  if Assigned(FOnSendCommand) then
    FOnSendCommand(Self);
end;

procedure TCommandHistory.EditKeyDown(Sender: TObject; var Key: Word;
  var KeyChar: Char; Shift: TShiftState);
begin
  if FHistory.Count > 0 then
  begin
    if Key = vkUp then
    begin
      NavigateUp;
      Key := 0;
      Exit;
    end;
    if Key = vkDown then
    begin
      NavigateDown;
      Key := 0;
      Exit;
    end;
  end;

  if Key = vkReturn then
  begin
    DoSendCommand;
    Key := 0;
  end;
end;

procedure TCommandHistory.EditChange(Sender: TObject);
begin
  if FNavigating then Exit;

  // ≈сли пользователь начал редактировать, выходим из режима истории
  if FIndex <> -1 then
    ResetNavigation
  else
    FEditTextBefore := FEdit.Text;
end;

end.
