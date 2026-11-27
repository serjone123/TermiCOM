unit COMPortsList;

interface

uses
  System.SysUtils,
  System.Classes,
  System.RegularExpressions,
  System.Generics.Defaults,
  System.Generics.Collections,
  Winapi.Windows, System.Win.Registry;

type
  /// <summary>
  /// Структура, описывающая один COM-порт
  /// </summary>
  TComPortInfo = record
    PortName: string;     // Имя порта, например: 'COM3'
    DeviceName: string;   // Имя устройства, например: 'USB Serial Port'
    FriendlyName: string; // Полное имя из Диспетчера устройств: 'USB Serial Port (COM3)'
    IsBusy: Boolean;      // True, если порт занят другой программой
    BusyBy: string;       // Задел на будущее: имя процесса, занявшего порт
  end;

  /// <summary>
  /// Класс-хелпер для получения и хранения списка COM-портов
  /// </summary>
  TComPortHelper = class
  private
    class var FPorts: TList<TComPortInfo>;

    // Внутренние вспомогательные методы
    class function ReadPortNameFromRegistry(const AInstanceId: string): string;
    class function CheckPortBusy(const APortName: string): Boolean;

    class constructor Create;
    class destructor Destroy;
  public
    // Pure parsing helpers (public for tests)
    class function ExtractPortName(const AFriendlyName: string): string;
    class function ExtractDeviceName(const AFriendlyName: string): string;
    class function TrailingNumber(const APortName: string): Integer;

    /// <summary> Обновляет внутренний список портов (перечисляет устройства и проверяет их занятость) </summary>
    class procedure Refresh;

    /// <summary> Возвращает количество найденных портов </summary>
    class function Count: Integer;

    /// <summary> Возвращает имя порта (COMx) по индексу в списке </summary>
    class function GetPortName(AIndex: Integer): string;

    /// <summary> Возвращает полную информацию о порте по индексу </summary>
    class function GetPortInfo(AIndex: Integer): TComPortInfo;

    /// <summary> Прямой доступ к списку для привязки к UI </summary>
    class property Ports: TList<TComPortInfo> read FPorts;
  end;

implementation

const
  GUID_DEVINTERFACE_COMPORT: TGUID = '{86E0D1E0-8089-11D0-9CE4-08003E301F73}';
  DIGCF_PRESENT         = $00000002;
  DIGCF_DEVICEINTERFACE = $00000010;
  SPDRP_FRIENDLYNAME    = $0000000C;

type
  HDEVINFO = THandle;

{$A4}
  TSPDevInfoData = packed record
    cbSize: DWORD;
    ClassGuid: TGUID;
    DevInst: DWORD;
    Reserved: ULONG_PTR;
  end;

  TSPDeviceInterfaceData = packed record
    cbSize: DWORD;
    InterfaceClassGuid: TGUID;
    Flags: DWORD;
    Reserved: ULONG_PTR;
  end;

  TSPDeviceInterfaceDetailData = packed record
    cbSize: DWORD;
    DevicePath: array[0..0] of WideChar;
  end;
  PSPDeviceInterfaceDetailData = ^TSPDeviceInterfaceDetailData;

function SetupDiGetClassDevs(ClassGuid: PGUID; Enumerator: PWideChar; hwndParent: HWND; Flags: DWORD): HDEVINFO; stdcall; external 'setupapi.dll' name 'SetupDiGetClassDevsW';
function SetupDiEnumDeviceInterfaces(DeviceInfoSet: HDEVINFO; DeviceInfoData: Pointer; const InterfaceClassGuid: TGUID; MemberIndex: DWORD; var DeviceInterfaceData: TSPDeviceInterfaceData): Bool; stdcall; external 'setupapi.dll' name 'SetupDiEnumDeviceInterfaces';
function SetupDiGetDeviceInterfaceDetail(DeviceInfoSet: HDEVINFO; DeviceInterfaceData: Pointer; DeviceInterfaceDetailData: Pointer; DeviceInterfaceDetailDataSize: DWORD; RequiredSize: PDWORD; DeviceInfoData: Pointer): Bool; stdcall; external 'setupapi.dll' name 'SetupDiGetDeviceInterfaceDetailW';
function SetupDiGetDeviceRegistryProperty(DeviceInfoSet: HDEVINFO; const DeviceInfoData: TSPDevInfoData; Property_: DWORD; PropertyRegDataType: PDWORD; PropertyBuffer: PBYTE; PropertyBufferSize: DWORD; RequiredSize: PDWORD): Bool; stdcall; external 'setupapi.dll' name 'SetupDiGetDeviceRegistryPropertyW';
function SetupDiDestroyDeviceInfoList(DeviceInfoSet: HDEVINFO): Bool; stdcall; external 'setupapi.dll' name 'SetupDiDestroyDeviceInfoList';
function SetupDiGetDeviceInstanceId(DeviceInfoSet: HDEVINFO; DeviceInfoData: Pointer; InstanceId: PWideChar; InstanceIdSize: DWORD; RequiredSize: PDWORD): Bool; stdcall; external 'setupapi.dll' name 'SetupDiGetDeviceInstanceIdW';

{ TComPortHelper }

class constructor TComPortHelper.Create;
begin
  FPorts := TList<TComPortInfo>.Create;
end;

class destructor TComPortHelper.Destroy;
begin
  FPorts.Free;
end;

class function TComPortHelper.ExtractPortName(const AFriendlyName: string): string;
var
  Match: TMatch;
begin
  Result := '';
  // Ищем формат "(COMx)" в конце строки
  Match := TRegEx.Match(AFriendlyName, '\((COM\d+)\)', [roIgnoreCase]);
  if Match.Success then
    Result := Match.Groups[1].Value.ToUpper
  else
  begin
    // Фоллбэк: если скобок нет, ищем просто COMx
    Match := TRegEx.Match(AFriendlyName, '(COM\d+)', [roIgnoreCase]);
    if Match.Success then
      Result := Match.Value.ToUpper;
  end;
end;

class function TComPortHelper.ExtractDeviceName(const AFriendlyName: string): string;
begin
  // Убираем "(COMx)" из конца строки, чтобы получить чистое имя устройства
  Result := Trim(TRegEx.Replace(AFriendlyName, '\s*\([^()]+\)\s*$', '', [roIgnoreCase]));
  if Result.IsEmpty then
    Result := AFriendlyName;
end;

class function TComPortHelper.ReadPortNameFromRegistry(const AInstanceId: string): string;
var
  Reg: TRegistry;
  KeyName: string;
begin
  Result := '';
  if AInstanceId.IsEmpty then Exit;

  KeyName := 'SYSTEM\CurrentControlSet\Enum\' + AInstanceId + '\Device Parameters';
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_LOCAL_MACHINE;
    if Reg.OpenKeyReadOnly(KeyName) then
      Result := Trim(Reg.ReadString('PortName'));
  except
    Result := '';
  end;
  Reg.Free;
end;

class function TComPortHelper.TrailingNumber(const APortName: string): Integer;
var
  I, Start: Integer;
begin
  Result := 0;
  Start := Length(APortName) + 1;
  for I := Length(APortName) downto 1 do
  begin
    if (APortName[I] >= '0') and (APortName[I] <= '9') then
      Start := I
    else
      Break;
  end;
  if Start <= Length(APortName) then
    Result := StrToIntDef(Copy(APortName, Start, Length(APortName) - Start + 1), 0);
end;
class function TComPortHelper.CheckPortBusy(const APortName: string): Boolean;
var
  PortHandle: THandle;
  PortPath: string;
begin
  Result := False;
  if APortName.IsEmpty then Exit;

  // Префикс '\\.\' обязателен для портов >= COM10
  PortPath := '\\.\' + APortName;

  // Пытаемся открыть порт монопольно (sharing = 0)
  PortHandle := CreateFile(
    PChar(PortPath),
    GENERIC_READ or GENERIC_WRITE,
    0,
    nil,
    OPEN_EXISTING,
    FILE_ATTRIBUTE_NORMAL,
    0
  );

  if PortHandle = INVALID_HANDLE_VALUE then
  begin
    // Если не открылся, считаем его занятым (или недоступным)
    Result := GetLastError in [ERROR_ACCESS_DENIED, ERROR_SHARING_VIOLATION,
      ERROR_LOCK_VIOLATION];
  end
  else
  begin
    // Если открылся, он свободен. Сразу закрываем!
    CloseHandle(PortHandle);
    Result := False;
  end;
end;

class procedure TComPortHelper.Refresh;
var
  HDevInfo: THandle;
  DevInterfaceData: TSPDeviceInterfaceData;
  DevInfoData: TSPDevInfoData;
  DeviceIndex: DWORD;
  RequiredSize: DWORD;
  DevInterfaceDetailData: PSPDeviceInterfaceDetailData;
  FriendlyName: array[0..255] of WideChar;
  InstanceId: array[0..255] of WideChar;
  PortName: string;
  PortInfo: TComPortInfo;
begin
  FPorts.Clear;

  HDevInfo := SetupDiGetClassDevs(@GUID_DEVINTERFACE_COMPORT, nil, 0, DIGCF_PRESENT or DIGCF_DEVICEINTERFACE);
  if HDevInfo = INVALID_HANDLE_VALUE then Exit;

  try
    DeviceIndex := 0;
    DevInterfaceData.cbSize := SizeOf(TSPDeviceInterfaceData);

    while SetupDiEnumDeviceInterfaces(HDevInfo, nil, GUID_DEVINTERFACE_COMPORT, DeviceIndex, DevInterfaceData) do
    begin
      RequiredSize := 0;
      SetupDiGetDeviceInterfaceDetail(HDevInfo, @DevInterfaceData, nil, 0, @RequiredSize, nil);

      if RequiredSize > 0 then
      begin
        GetMem(DevInterfaceDetailData, RequiredSize);
        try
          DevInterfaceDetailData^.cbSize := SizeOf(DWORD) + SizeOf(WideChar);
          DevInfoData.cbSize := SizeOf(TSPDevInfoData);

          if SetupDiGetDeviceInterfaceDetail(HDevInfo, @DevInterfaceData, DevInterfaceDetailData, RequiredSize, nil, @DevInfoData) then
          begin
            FillChar(FriendlyName, SizeOf(FriendlyName), 0);
            if SetupDiGetDeviceRegistryProperty(HDevInfo, DevInfoData, SPDRP_FRIENDLYNAME, nil, PBYTE(@FriendlyName), SizeOf(FriendlyName), nil) then
            begin
              PortInfo.FriendlyName := FriendlyName;
              FillChar(InstanceId, SizeOf(InstanceId), 0);
              PortName := '';
              if SetupDiGetDeviceInstanceId(HDevInfo, @DevInfoData,
                @InstanceId, Length(InstanceId), nil) then
              begin
                SetString(PortName, PWideChar(@InstanceId[0]),
                  StrLen(PWideChar(@InstanceId[0])));
                PortName := ReadPortNameFromRegistry(PortName);
              end;
              if PortName.IsEmpty then
                PortName := ExtractPortName(PortInfo.FriendlyName);
              PortInfo.PortName := PortName;
              PortInfo.DeviceName := ExtractDeviceName(PortInfo.FriendlyName);
              PortInfo.IsBusy := CheckPortBusy(PortInfo.PortName);
              PortInfo.BusyBy := ''; // Задел на будущее

              if not PortInfo.PortName.IsEmpty then
                FPorts.Add(PortInfo);
            end;
          end;
        finally
          FreeMem(DevInterfaceDetailData);
        end;
      end;
      Inc(DeviceIndex);
    end;
  finally
    SetupDiDestroyDeviceInfoList(HDevInfo);
  end;

  // Сортируем список по числовому значению порта (COM1, COM2, COM10...)
  FPorts.Sort(TComparer<TComPortInfo>.Construct(
    function(const Left, Right: TComPortInfo): Integer
    var
      NumL, NumR: Integer;
    begin
      NumL := TrailingNumber(Left.PortName);
      NumR := TrailingNumber(Right.PortName);
      if NumL <> NumR then
        Result := NumL - NumR
      else
        Result := CompareText(Left.PortName, Right.PortName);
    end
  ));
end;

class function TComPortHelper.Count: Integer;
begin
  Result := FPorts.Count;
end;

class function TComPortHelper.GetPortName(AIndex: Integer): string;
begin
  if (AIndex >= 0) and (AIndex < FPorts.Count) then
    Result := FPorts[AIndex].PortName
  else
    Result := '';
end;

class function TComPortHelper.GetPortInfo(AIndex: Integer): TComPortInfo;
begin
  if (AIndex >= 0) and (AIndex < FPorts.Count) then
    Result := FPorts[AIndex]
  else
    raise EListError.CreateFmt('Index %d out of bounds', [AIndex]);
end;

end.
