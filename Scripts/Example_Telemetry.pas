program ExampleTelemetry;

// Demo: a small telemetry device.
// Commands: help, *IDN?, VOLT?, CURR?, TEMP?, CNT?, *ERR?

var
  S: string;
  Counter: Integer;

begin
  S := UpperCase(Trim(InputData));

  if (S = 'HELP') or (S = '?') then
    OutputData := 'Example Telemetry'#13#10 +
      '*IDN?   - identification'#13#10 +
      'VOLT?   - voltage, V'#13#10 +
      'CURR?   - current, A'#13#10 +
      'TEMP?   - temperature, C'#13#10 +
      'CNT?    - request counter'#13#10 +
      '*ERR?   - last error'#13#10
  else if Pos('*IDN?', S) > 0 then
    OutputData := 'TermiCOM,Example Telemetry,1.0,DEMO'#13#10
  else if Pos('VOLT?', S) > 0 then
    OutputData := '12.34'#13#10
  else if Pos('CURR?', S) > 0 then
    OutputData := '0.56'#13#10
  else if Pos('TEMP?', S) > 0 then
    OutputData := '36.6'#13#10
  else if Pos('CNT?', S) > 0 then
  begin
    Counter := Counter + 1;
    OutputData := IntToStr(Counter) + #13#10;
  end
  else if Pos('*ERR?', S) > 0 then
    OutputData := '0,"No error"'#13#10
  else
    OutputData := 'ERROR: unknown command'#13#10;
end.
