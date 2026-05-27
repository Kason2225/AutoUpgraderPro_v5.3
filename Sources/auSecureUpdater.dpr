program auSecureUpdater;

{$APPTYPE GUI}

uses
  Winapi.Windows,
  System.Classes,
  System.SysUtils,
  System.IOUtils;

const
  TMPExt = '.uTMP';
  BackupExt = '.auBackup';
  QueueFileName = 'UpgraderQueue.txt';
  AfterUpgradeParam = '/afterupgrade';

function NormalizeRestartParams(const Value: string): string;
begin
  Result := Value;
  if (Result <> '') and (Result[1] = '+') then
    Delete(Result, 1, 1);

  if SameText(Copy(Result, 1, Length(AfterUpgradeParam)), AfterUpgradeParam) and
    (Result <> '') and CharInSet(Result[Length(Result)], ['0'..'9']) then
    Delete(Result, Length(Result), 1);
end;

function QuoteParam(const Value: string): string;
begin
  Result := '"' + StringReplace(Value, '"', '\"', [rfReplaceAll]) + '"';
end;

procedure AddUniqueFile(List: TStrings; const FileName: string);
begin
  if (FileName <> '') and (List.IndexOf(FileName) < 0) then
    List.Add(FileName);
end;

procedure LoadQueue(List: TStrings; const AppFileName: string);
var
  QueueFile, AppDir, TempFile, TargetFile: string;
  SearchRec: TSearchRec;
begin
  QueueFile := TPath.Combine(TPath.GetTempPath, QueueFileName);
  if TFile.Exists(QueueFile) then
    List.LoadFromFile(QueueFile);

  AppDir := ExtractFilePath(AppFileName);
  if FindFirst(AppDir + '*' + TMPExt, faAnyFile, SearchRec) = 0 then
  begin
    try
      repeat
        TempFile := AppDir + SearchRec.Name;
        TargetFile := Copy(TempFile, 1, Length(TempFile) - Length(TMPExt));
        AddUniqueFile(List, TargetFile);
      until FindNext(SearchRec) <> 0;
    finally
      FindClose(SearchRec);
    end;
  end;
end;

function CanWriteFile(const FileName: string): Boolean;
var
  FileStream: TFileStream;
  CreatedEmptyFile: Boolean;
begin
  Result := False;
  CreatedEmptyFile := False;
  try
    if TFile.Exists(FileName) then
      FileStream := TFileStream.Create(FileName, fmOpenReadWrite or fmShareExclusive)
    else
    begin
      FileStream := TFileStream.Create(FileName, fmCreate or fmShareExclusive);
      CreatedEmptyFile := True;
    end;
    try
      Result := True;
    finally
      FileStream.Free;
      if CreatedEmptyFile and TFile.Exists(FileName) then
        TFile.Delete(FileName);
    end;
  except
    Result := False;
  end;
end;

function WaitUntilWritable(const FileName: string; TimeoutMS: Cardinal): Boolean;
var
  StartTick: Cardinal;
begin
  StartTick := GetTickCount;
  repeat
    if CanWriteFile(FileName) then
      Exit(True);
    Sleep(250);
  until GetTickCount - StartTick >= TimeoutMS;
  Result := False;
end;

procedure RestoreBackups(const Targets: TStrings);
var
  I: Integer;
  TargetFile, BackupFile: string;
begin
  for I := 0 to Targets.Count - 1 do
  begin
    TargetFile := Targets[I];
    BackupFile := TargetFile + BackupExt;
    if not TFile.Exists(BackupFile) then
      Continue;

    try
      if TFile.Exists(TargetFile) then
        TFile.Delete(TargetFile);
      TFile.Move(BackupFile, TargetFile);
    except
    end;
  end;
end;

function InstallFiles(const Targets: TStrings): Boolean;
var
  I: Integer;
  TargetFile, TempFile, BackupFile: string;
begin
  Result := False;
  for I := 0 to Targets.Count - 1 do
  begin
    TargetFile := Trim(Targets[I]);
    if TargetFile = '' then
      Continue;

    TempFile := TargetFile + TMPExt;
    BackupFile := TargetFile + BackupExt;
    if not TFile.Exists(TempFile) then
      Continue;

    if not WaitUntilWritable(TargetFile, 30000) then
      Exit;

    try
      TDirectory.CreateDirectory(ExtractFilePath(TargetFile));

      if TFile.Exists(TargetFile) then
      begin
        if not TFile.Exists(BackupFile) then
          TFile.Move(TargetFile, BackupFile)
        else
          TFile.Delete(TargetFile);
      end;

      TFile.Move(TempFile, TargetFile);
    except
      Exit;
    end;
  end;

  Result := True;
end;

procedure RelaunchApplication(const AppFileName, RestartParams: string);
var
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
  CommandLine, WorkDir: string;
begin
  FillChar(StartupInfo, SizeOf(StartupInfo), 0);
  FillChar(ProcessInfo, SizeOf(ProcessInfo), 0);
  StartupInfo.cb := SizeOf(StartupInfo);

  CommandLine := QuoteParam(AppFileName);
  if RestartParams <> '' then
    CommandLine := CommandLine + ' ' + RestartParams;

  WorkDir := ExtractFilePath(AppFileName);
  if CreateProcess(PChar(AppFileName), PChar(CommandLine), nil, nil, False, 0,
    nil, PChar(WorkDir), StartupInfo, ProcessInfo) then
  begin
    CloseHandle(ProcessInfo.hThread);
    CloseHandle(ProcessInfo.hProcess);
  end;
end;

var
  Targets: TStringList;
  AppFileName, RestartParams: string;
begin
  AppFileName := ParamStr(1);
  RestartParams := NormalizeRestartParams(ParamStr(2));

  if AppFileName = '' then
    Exit;

  Targets := TStringList.Create;
  try
    LoadQueue(Targets, AppFileName);
    if InstallFiles(Targets) then
      RelaunchApplication(AppFileName, RestartParams)
    else
      RestoreBackups(Targets);
  finally
    Targets.Free;
  end;
end.
