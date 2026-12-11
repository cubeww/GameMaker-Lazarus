unit Maker_Compile;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  RichMemo;

type
  TCompileCreateNormalFunc = function(const FileName: string; Target: Integer): string;
  TCompileCreateTestFunc = function(const FileName: string; Debug: Boolean; Target: Integer): string;

  TCompileForm = class(TForm)
    Memo1: TRichMemo;
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    procedure SaveOutput(Target: Integer; const FileName: string);
    procedure Run(Target: Integer; const FileName: string; Debug: Boolean);
  end;

var
  CompileForm: TCompileForm;
  g_AssetCompilerLocation: string = '';
  g_CPPRunnerLocation: string = '';
  g_WebBrowserLocation: string = '';
  g_HTMLRunnerLocation: string = '';
  Compile_OnCreateNormal: TCompileCreateNormalFunc = nil;
  Compile_OnCreateTest: TCompileCreateTestFunc = nil;

procedure Compile_AppendOutput(AMemo: TRichMemo; const AText: string);
procedure Compile_ExecuteConsole(const CommandLine: string; AMemo: TRichMemo;
  const WorkDir: string = '');

implementation

uses
  {$IFDEF WINDOWS}
  Windows,
  {$ELSE}
  Process,
  {$ENDIF}
  Support_File, Maker_Preferences;

{$R *.lfm}

const
  COMPILE_SEPARATOR = '-----------------------------------------------------------' + #13#10;
  EM_SCROLLCARET = $00B7;

procedure Compile_AppendOutput(AMemo: TRichMemo; const AText: string);
var
  PrevHide: Boolean;
begin
  if AMemo = nil then
    Exit;
  AMemo.Lines.Text := AMemo.Lines.Text + AText;
  PrevHide := AMemo.HideSelection;
  try
    AMemo.HideSelection := False;
    AMemo.SelStart := Length(AMemo.Text);
    AMemo.Perform(EM_SCROLLCARET, 0, 0);
  finally
    AMemo.HideSelection := PrevHide;
  end;
end;

procedure Compile_ExecuteConsole(const CommandLine: string; AMemo: TRichMemo;
  const WorkDir: string = '');
{$IFDEF WINDOWS}
const
  READ_BUFFER_SIZE = 2400; // 0x960 as in GM 8.1
var
  PipeAttr: TSecurityAttributes;
  ReadPipe, WritePipe: THandle;
  StartupInfo: TStartupInfoW;
  ProcInfo: TProcessInformation;
  Buffer: PAnsiChar;
  BytesRead, BytesAvail: DWORD;
  WaitRes: DWORD;
  CmdW, DirW: WideString;
  DirPtr: PWideChar;
begin
  PipeAttr.nLength := SizeOf(TSecurityAttributes);
  PipeAttr.bInheritHandle := True;
  PipeAttr.lpSecurityDescriptor := nil;

  if CreatePipe(ReadPipe, WritePipe, @PipeAttr, 0) then
  begin
    Buffer := AllocMem(READ_BUFFER_SIZE + 1);
    try
      FillChar(StartupInfo, SizeOf(StartupInfo), 0);
      StartupInfo.cb := SizeOf(StartupInfo);
      StartupInfo.hStdOutput := WritePipe;
      StartupInfo.hStdError := WritePipe;
      StartupInfo.hStdInput := ReadPipe;
      StartupInfo.dwFlags := STARTF_USESTDHANDLES or STARTF_USESHOWWINDOW;
      StartupInfo.wShowWindow := SW_HIDE;

      CmdW := WideString(CommandLine);
      UniqueString(CmdW);
      if WorkDir <> '' then
      begin
        DirW := WideString(WorkDir);
        DirPtr := PWideChar(DirW);
      end
      else
      begin
        DirW := WideString(GetCurrentDir);
        DirPtr := PWideChar(DirW);
      end;

      FillChar(ProcInfo, SizeOf(ProcInfo), 0);
      if CreateProcessW(nil, PWideChar(CmdW), @PipeAttr, @PipeAttr, True,
        NORMAL_PRIORITY_CLASS, nil, DirPtr, StartupInfo, ProcInfo) then
      begin
        try
          repeat
            WaitRes := WaitForSingleObject(ProcInfo.hProcess, 100);
            Application.ProcessMessages;
            BytesAvail := 0;
            PeekNamedPipe(ReadPipe, nil, 0, nil, @BytesAvail, nil);
            if BytesAvail <> 0 then
            begin
              BytesRead := 0;
              if ReadFile(ReadPipe, Buffer^, READ_BUFFER_SIZE, BytesRead, nil) and (BytesRead > 0) then
              begin
                Buffer[BytesRead] := #0;
                OemToCharA(Buffer, Buffer);
                Compile_AppendOutput(AMemo, string(AnsiString(Buffer)));
              end;
            end;
          until WaitRes <> WAIT_TIMEOUT;

          repeat
            BytesAvail := 0;
            PeekNamedPipe(ReadPipe, nil, 0, nil, @BytesAvail, nil);
            if BytesAvail <> 0 then
            begin
              BytesRead := 0;
              if ReadFile(ReadPipe, Buffer^, READ_BUFFER_SIZE, BytesRead, nil) and (BytesRead > 0) then
              begin
                Buffer[BytesRead] := #0;
                OemToCharA(Buffer, Buffer);
                Compile_AppendOutput(AMemo, string(AnsiString(Buffer)));
              end;
            end;
          until BytesAvail < READ_BUFFER_SIZE;
        finally
          CloseHandle(ProcInfo.hProcess);
          CloseHandle(ProcInfo.hThread);
        end;
      end;
    finally
      FreeMem(Buffer);
      CloseHandle(ReadPipe);
      CloseHandle(WritePipe);
    end;
  end;
end;
{$ELSE}
var
  Proc: TProcess;
  Buf: array[0..2399] of AnsiChar;
  Count: LongInt;
begin
  Proc := TProcess.Create(nil);
  try
    {$PUSH}{$WARN SYMBOL_DEPRECATED OFF}
    Proc.CommandLine := CommandLine;
    {$POP}
    if WorkDir <> '' then
      Proc.CurrentDirectory := WorkDir;
    Proc.Options := [poUsePipes, poStderrToOutPut, poNoConsole];
    try
      Proc.Execute;
      while Proc.Running do
      begin
        Application.ProcessMessages;
        if Proc.Output.NumBytesAvailable > 0 then
        begin
          Count := Proc.Output.Read(Buf, SizeOf(Buf) - 1);
          if Count > 0 then
          begin
            Buf[Count] := #0;
            Compile_AppendOutput(AMemo, string(AnsiString(Buf)));
          end;
        end
        else
          Sleep(20);
      end;
      while Proc.Output.NumBytesAvailable > 0 do
      begin
        Count := Proc.Output.Read(Buf, SizeOf(Buf) - 1);
        if Count > 0 then
        begin
          Buf[Count] := #0;
          Compile_AppendOutput(AMemo, string(AnsiString(Buf)));
        end;
      end;
    except
    end;
  finally
    Proc.Free;
  end;
end;
{$ENDIF}

procedure TCompileForm.Button1Click(Sender: TObject);
begin
end;

procedure TCompileForm.SaveOutput(Target: Integer; const FileName: string);
var
  OutFile, Cmd: string;
begin
  if Assigned(Compile_OnCreateNormal) then
    OutFile := Compile_OnCreateNormal(FileName, Target)
  else
    OutFile := FileName;

  if OutFile = '' then
    Exit;

  case Target of
    2: // iOS
      begin
        Memo1.Clear;
        Show;
        Cmd := '"' + g_AssetCompilerLocation + '" /c /m=ios "' + OutFile + '"';
        Compile_ExecuteConsole(Cmd, Memo1);
      end;
    3: // Android
      begin
        Memo1.Clear;
        Show;
        Cmd := '"' + g_AssetCompilerLocation + '" /c /m=android "' + OutFile + '"';
        Compile_ExecuteConsole(Cmd, Memo1);
      end;
    4: // PSP
      begin
        Memo1.Clear;
        Show;
        Cmd := '"' + g_AssetCompilerLocation + '" /c /m=psp "' + OutFile + '"';
        Compile_ExecuteConsole(Cmd, Memo1);
      end;
    5: // HTML5
      begin
        Memo1.Clear;
        Show;
        Cmd := '"' + g_AssetCompilerLocation + '" /c /m=html5 /wt "' + OutFile +
          '" /HTMLRunner="' + g_HTMLRunnerLocation + '"';
        Compile_ExecuteConsole(Cmd, Memo1);
      end;
  end;
end;

procedure TCompileForm.Run(Target: Integer; const FileName: string; Debug: Boolean);
var
  TestFile, WorkDir, TargetFile, Cmd, TracePath: string;
begin
  if Assigned(Compile_OnCreateTest) then
    TestFile := Compile_OnCreateTest(FileName, Debug, Target)
  else
    TestFile := FileName;

  if TestFile = '' then
    Exit;

  WorkDir := ExtractFilePath(FileName);
  if WorkDir = '' then
    WorkDir := ExtractFilePath(TestFile);

  if pref_hidewait then
  begin
    if Application.MainForm <> nil then
      Application.MainForm.Hide;
    Hide;
  end;

  try
    case Target of
      0: // Windows
        begin
          {$IFDEF WINDOWS}
          if Debug then
            SetEnvironmentVariableW('YYLOG_TRACE', '1')
          else
            SetEnvironmentVariableW('YYLOG_TRACE', '0');
          {$ENDIF}
          if not File_ShellExecute(TestFile, '', WorkDir, pref_hidewait) then
            ShowMessage('Failed to run the game.');
          if Debug and pref_showdebugtrace then
          begin
            TracePath := ExtractFilePath(TestFile) + 'Trace.log';
            File_ShellExecute('notepad.exe', '"' + TracePath + '"', '', False);
          end;
        end;
      1: // iOS simulator
        begin
          Memo1.Clear;
          Show;
          Cmd := '"' + g_AssetCompilerLocation + '" /c /m=ios "' + TestFile + '"';
          Compile_ExecuteConsole(Cmd, Memo1);
          TargetFile := ChangeFileExt(TestFile, '.ios');
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Compile_AppendOutput(Memo1, 'executing ' + TargetFile + #13#10);
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Cmd := '"' + g_CPPRunnerLocation + '" -game ' + TargetFile;
          Compile_ExecuteConsole(Cmd, Memo1, WorkDir);
        end;
      2: // iOS
        begin
          Memo1.Clear;
          Show;
          Cmd := '"' + g_AssetCompilerLocation + '" /c /m=ios "' + TestFile + '"';
          Compile_ExecuteConsole(Cmd, Memo1);
          TargetFile := ChangeFileExt(TestFile, '.ios');
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Compile_AppendOutput(Memo1, 'executing ' + TargetFile + #13#10);
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Cmd := '"' + g_CPPRunnerLocation + '" -game "' + TargetFile + '"';
          Compile_ExecuteConsole(Cmd, Memo1, WorkDir);
        end;
      3: // Android
        begin
          Memo1.Clear;
          Show;
          Cmd := '"' + g_AssetCompilerLocation + '" /c /m=android "' + TestFile + '"';
          Compile_ExecuteConsole(Cmd, Memo1);
          TargetFile := ChangeFileExt(TestFile, '.droid');
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Compile_AppendOutput(Memo1, 'executing ' + TargetFile + #13#10);
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Cmd := '"' + g_CPPRunnerLocation + '" -game "' + TargetFile + '"';
          Compile_ExecuteConsole(Cmd, Memo1, WorkDir);
        end;
      4: // PSP
        begin
          Memo1.Clear;
          Show;
          Cmd := '"' + g_AssetCompilerLocation + '" /c /m=psp "' + TestFile + '"';
          Compile_ExecuteConsole(Cmd, Memo1);
          TargetFile := ChangeFileExt(TestFile, '.psp');
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Compile_AppendOutput(Memo1, 'executing ' + TargetFile + #13#10);
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Cmd := '"' + g_CPPRunnerLocation + '" -game "' + TargetFile + '"';
          Compile_ExecuteConsole(Cmd, Memo1, WorkDir);
        end;
      5: // HTML5
        begin
          Memo1.Clear;
          Show;
          Cmd := '"' + g_AssetCompilerLocation + '" /c /m=html5 /wt "' + TestFile +
            '" /HTMLRunner="' + g_HTMLRunnerLocation + '"';
          Compile_ExecuteConsole(Cmd, Memo1);
          TargetFile := ExcludeTrailingPathDelimiter(ExtractFilePath(TestFile)) + '\index.html';
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          Compile_AppendOutput(Memo1, 'executing ' + TargetFile + #13#10);
          Compile_AppendOutput(Memo1, COMPILE_SEPARATOR);
          if g_WebBrowserLocation <> '' then
            File_ShellExecute(g_WebBrowserLocation, '"' + ExtractFilePath(TestFile) + '/index.html"',
              ExtractFilePath(TestFile), False)
          else
            File_ShellExecute('open', ExtractFilePath(TestFile) + '/index.html',
              ExtractFilePath(TestFile), False);
        end;
    end;
  finally
    if pref_hidewait then
    begin
      if FileExists(TestFile) then
        SysUtils.DeleteFile(TestFile);
      if Application.MainForm <> nil then
        Application.MainForm.Show;
    end;
  end;
end;

end.
