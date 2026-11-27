program ExampleEcho;

// Demo: echo and a simple command menu.
// Commands: help, ping, echo TEXT, upper TEXT

var
  Cmd: string;

begin
  Cmd := LowerCase(Trim(InputData));

  if (Cmd = 'help') or (Cmd = '?') then
    OutputData := 'Example Echo'#13#10 +
      'ping        - reply pong'#13#10 +
      'echo TEXT   - repeat TEXT'#13#10 +
      'upper TEXT  - uppercase TEXT'#13#10
  else if Cmd = 'ping' then
    OutputData := 'pong'#13#10
  else if Pos('echo ', Cmd) = 1 then
    OutputData := Copy(InputData, 6, Length(InputData) - 5) + #13#10
  else if Pos('upper ', Cmd) = 1 then
    OutputData := UpperCase(Copy(InputData, 7, Length(InputData) - 6)) + #13#10
  else
    OutputData := 'Unknown command. Type help.'#13#10;
end.
