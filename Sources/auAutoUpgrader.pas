{ *******************************************************************************

  AutoUpgrader Professional
  FILE: auAutoUpgrader.pas - AutoUpgrader component.

  Copyright (c) 1998-2004 UtilMind Solutions
  All rights reserved.
  E-Mail: info@utilmind.com
  WWW: http://www.utilmind.com, http://www.appcontrols.com

  The entire contents of this file is protected by International Copyright
  Laws. Unauthorized reproduction, reverse-engineering, and distribution of all
  or any portion of the code contained in this file is strictly prohibited and
  may result in severe civil and criminal penalties and will be prosecuted to
  the maximum extent possible under the law.

  ******************************************************************************* }
{$I auDefines.inc}
unit auAutoUpgrader;

interface

uses
  winapi.Windows, winapi.Messages, system.Classes, system.IOUtils, System.Hash,
  vcl.Controls, vcl.Graphics,
  auHTTP, auUtils;

const
  LanguageResEntryPoint = 45000;

  auWizardTitle = 0;
  auDownloadingFiles = 1;
  auUpdateCompleted = 2;
  auCurrentFile = 3;
  auAllFiles = 4;
  auDownloadingFrom = 5;
  auFileSize = 6;
  auTransferRate = 7;
  auEstimatedTime = 8;
  auDownloadingOf = 9;
  auSuccessUpdate = 10;
  auEnterPassword = 11;
  auUsername = 12;
  auPassword = 13;

  auYes = 14;
  auNo = 15;
  auOK = 16;
  auCancel = 17;
  auNext = 18;
  auLater = 19;

  auWarning = 20;
  auError = 21;
  auPreparing = 22;
  auWelcome = 23;
  auNoUpdate = 24;
  auNoInfoFile = 25;
  auHostUnreachable = 26;
  auInterrupt = 27;
  auLostFile = 28;
  auPasswordRequired = 29;
  auConnectionLost = 30;

  auAutoUpgraderStr = LanguageResEntryPoint - 1;
  auDelphiStr = LanguageResEntryPoint - 2;
  auAppTitle = LanguageResEntryPoint - 3;

type
  TauAutoUpgrader = class;
  TauAutoUpgraderLanguage = (wlAuto, wlEnglish, wlRussian, wlGerman, wlFrench,
    wlSpanish, wlPortuguese, wlPortugueseBrazilian, wlItalian, wlDutch,
    wlDanish, wlSwedish, wlFinnish, wlEstonian, wlUkrainian, wlPolish, wlCzech,
    wlHungarian, wlRomanian, wlCatalan, wlBasque, wlAfrikaans,
    wlChineseTraditional, wlChineseSimplified, wlIndonesian, wlMalay,
    wlIcelandic, wlTurkish, wlNorwegian, wlSlovak);
  TacMiscFilesUpgradeBehavior = (mfuAlwaysDownload, mfuOnlyIfSizeDifferent);
  TauAutoUpgraderVersionControl = (byDate, byNumber);
  TacUpgradeMethod = (umSelfUpgrade, umUseExternalSetup, umRedirectToURL);

  { InfoFile structure }
  TauAutoUpgraderInfo = class(TPersistent)
  private
    FFiles: TStrings;
    FUpgradeMethod: TacUpgradeMethod;
    FUpgradeMsg: String;

    procedure SetFiles(const Value: TStrings);
  public
    constructor Create;
    destructor Destroy; override;
  published
    property Files: TStrings read FFiles write SetFiles;
    property UpgradeMethod: TacUpgradeMethod read FUpgradeMethod
      write FUpgradeMethod default umSelfUpgrade;
    property UpgradeMsg: String read FUpgradeMsg write FUpgradeMsg;
  end;

  TauAutoUpgraderShowMessages = set of (mAskUpgrade, mConnLost,
    mHostUnreachable, mLostFile, mNoInfoFile, mNoUpdateAvailable,
    mPasswordRequest);

  TauAutoUpgraderWizard = class(TPersistent)
  private
    FEnabled: Boolean;
    FHideFileLocation: Boolean;
    FPicture: TPicture;
    FLanguage: TauAutoUpgraderLanguage;
    FStayOnTop: Boolean;

    procedure SetPicture(const Value: TPicture);
    procedure SetLanguage(Value: TauAutoUpgraderLanguage);
  public
    constructor Create(aOwner: TComponent);
    destructor Destroy; override;
  published
    property Enabled: Boolean read FEnabled write FEnabled default True;
    property HideFileLocation: Boolean read FHideFileLocation
      write FHideFileLocation default False;
    property Pic118x218: TPicture read FPicture write SetPicture;
    property Language: TauAutoUpgraderLanguage read FLanguage write SetLanguage
      default wlAuto;
    property StayOnTop: Boolean read FStayOnTop write FStayOnTop default True;
  end;

  { TauAutoUpgrader }
  TAUBeginUpgradeEvent = procedure(Sender: TObject; const UpgradeMsg: String;
    UpgradeMethod: TacUpgradeMethod; Files: TauStringList;
    var CanUpgrade: Boolean) of object;
  TAUEndUpgradeEvent = procedure(Sender: TObject;
    var RestartImediately: Boolean) of object;
  TAUFileStartEvent = procedure(Sender: TObject; const FileURL: String;
    FileSize: Integer; const FileTime: TDateTime; var CanUpgrade: Boolean)
    of object;
  TAUFileDoneEvent = procedure(Sender: TObject; const FileName: String)
    of object;
  TAUHostUnreachableEvent = procedure(Sender: TObject;
    const URL, Hostname: String) of object;
  TAULostFileEvent = procedure(Sender: TObject; const FileURL: String;
    ErrorCode: Integer; var ContinueUpgrade: Boolean) of object;
  TAUProgressEvent = procedure(Sender: TObject; const FileURL: String;
    FileSize, BytesRead, ElapsedTime, EstimatedTimeLeft: Integer;
    PercentsDone, TotalPercentsDone: Byte; TransferRate: Single) of object;

  TauAutoUpgrader = class(TauCustomHTTP)
  private
    FAutoCheck: Boolean;
    FAutoCheckDelay: Integer;
    FCacheOptions: TauCacheOptions;

    FInfoFile: TauAutoUpgraderInfo;
    FInfoFileURL: String;

    FVersionControl: TauAutoUpgraderVersionControl;
    FVersionDate: String;
    FVersionDateAutoSet: Boolean;
    FVersionNumber: String;

    FMiscFilesUpgrade: TacMiscFilesUpgradeBehavior;
    FRestartParams: String;
    FShowMessages: TauAutoUpgraderShowMessages;
    FWizard: TauAutoUpgraderWizard;
    FRequireHTTPS: Boolean;
    FAllowInsecureHTTP: Boolean;
    FRequireFileHash: Boolean;
    FRestrictTargetPaths: Boolean;
    FAllowedInstallDirs: TStrings;
    FRollbackEnabled: Boolean;
    FBackupExtension: String;
    FLastSecurityError: String;
    FLastRequestURL: String;
    FLastRedirectURL: String;
    FLastHTTPStatusCode: Integer;

    // events
    FOnBeginUpgrade: TAUBeginUpgradeEvent;
    FOnEndUpgrade: TAUEndUpgradeEvent;
    FOnLaterUpgrade: TNotifyEvent;
    FOnProgress: TAUProgressEvent;
    FOnFileStart: TAUFileStartEvent;
    FOnFileDone: TAUFileDoneEvent;
    FOnDoOwnCloseAppMethod: TNotifyEvent;
    FOnAfterRestart: TNotifyEvent;
    FOnSecurityError: TNotifyEvent;

    // error events
    FOnAborted: TNotifyEvent;
    FOnConnLost: TNotifyEvent;
    FOnHostUnreachable: TAUHostUnreachableEvent;
    FOnNoUpdateAvailable: TNotifyEvent;
    FOnNoInfoFile: TNotifyEvent;
    FOnLostFile: TAULostFileEvent;
    FOnPasswordRequest: TauHTTPPasswordRequestEvent;

    // internal variables
    FHandle: THandle;
    FAborted, FCanUpgrade, FJustCheckButDontUpgrade: Boolean;
    FAutoCheckDone, FIsAutoCheck: Boolean;
    FQueryInfoStage, FUpdatesReady: Boolean;
    FUpdateMethod: TacUpgradeMethod; // assigned after parsing of info-file
    FDownloadQueue: TauStringList;
    FCurrentFileName: String;
    FCurrentFileTime: TDateTime;
    FCurrentFileIndex: Integer;
    FRestarting: Boolean;
    FExpectedHashes: TauStringList;

    procedure SetAutoCheck(Value: Boolean);
    procedure SetQueryInfoStage(Value: Boolean);
    procedure SetRestartParams(const Value: String);
    procedure SetVersionDateAutoSet(Value: Boolean);
    procedure SetAllowedInstallDirs(const Value: TStrings);
    function IsDefaultParams: Boolean;

    // acHTTP events
    procedure HTTPHeaderInfo(Sender: TObject; ErrorCode: Integer;
      const RawHeadersCRLF, ContentType, ContentLanguage, ContentEncoding
      : String; ContentLength: Integer; const Location: String;
      const Date, LastModified, Expires: TDateTime; const ETag: String;
      var ContinueDownload: Boolean);
    procedure HTTPDone(Sender: TObject; const ContentType: String;
      FileSize: Integer; Stream: TStream);
    procedure HTTPDoneInterrupted(Sender: TObject);
    procedure HTTPProgress(Sender: TObject; const ContentType: String;
      FileSize, BytesRead, ElapsedTime, EstimatedTimeLeft: Integer;
      PercentsDone: Byte; TransferRate: Single; Stream: TStream);
    procedure HTTPConnLost(Sender: TObject; const ContentType: String;
      FileSize, BytesRead: Integer; Stream: TStream);
    procedure HTTPError(Sender: TObject; ErrorCode: Integer; Stream: TStream);
    procedure HTTPHostUnreachable(Sender: TObject);
    procedure HTTPPasswordRequest(Sender: TObject; const Realm: String;
      var TryAgain: Boolean);
    procedure HTTPRedirected(Sender: TObject; const NewURL: String);

    // internal subroutines
    procedure ParseInfoFile(Stream: TStream);
    procedure DoUpgrade(FirstFile: Boolean);
    procedure SafeTerminate(Imediately: Boolean = False);
    procedure Relaunch(const ParamStr: String);
    function CheckURLSecurity(const AURL: String): Boolean;
    function CheckTargetPathSecurity(const FileName: String): Boolean;
    function CheckDownloadedFileHash: Boolean;
    function CreateBackupFiles: Boolean;
    function SecurityError(const ErrorMessage: String): Boolean;

    procedure UpdateTimer;
  protected
    FWaitHandle: THandle;

    procedure WndProc(var Message: TMessage); virtual;
  public
    constructor Create(aOwner: TComponent); override;
    destructor Destroy; override;
    procedure Loaded; override;

    function CheckUpdate(JustCheckIsUpdateAvailable: Boolean = False): Boolean;
    // Check InfoURL for update. Returns True if update available and CanUpdate specified in OnBeginUpdate event handler
    procedure Abort(Imediately: Boolean = False);
    procedure RestartApplication(const Params: String = '');
    procedure DeleteTemporaryFiles; // JH8
    function RestoreBackupFiles: Boolean;
    procedure DeleteBackupFiles;

    property Aborted: Boolean read FAborted; // JH9
    property DownloadQueue: TauStringList read FDownloadQueue; // JH2
    property QInfoStage: Boolean read FQueryInfoStage write SetQueryInfoStage
      stored False;
    property Restarting: Boolean read FRestarting;
    property LastSecurityError: String read FLastSecurityError;
    property LastRequestURL: String read FLastRequestURL;
    property LastRedirectURL: String read FLastRedirectURL;
    property LastHTTPStatusCode: Integer read FLastHTTPStatusCode;
  published
    // derived properties
    property Proxy;
    property InternetOptions;
    property ThreadPriority;
    property TransferBufferSize;

    property HTTPUsername: String read FLoginUsername write FLoginUsername
      stored False;
    property HTTPPassword: String read FLoginPassword write FLoginPassword
      stored False;
    // derived events
    property OnProxyAuthenticationRequest;

    property AutoCheck: Boolean read FAutoCheck write SetAutoCheck
      default False;
    property AutoCheckDelay: Integer read FAutoCheckDelay write FAutoCheckDelay
      default 10000; // 10 seconds
    property CacheOptions read FCacheOptions write FCacheOptions
      default [coReloadIfNoExpireInformation, coReloadUpdatedObjects,
      coCreateTempFilesIfCantCache];
    property InfoFile: TauAutoUpgraderInfo read FInfoFile write FInfoFile;
    property InfoFileURL: String read FInfoFileURL write FInfoFileURL;
    property RestartParams: String read FRestartParams write SetRestartParams
      stored IsDefaultParams;

    property MiscFilesUpgrade: TacMiscFilesUpgradeBehavior
      read FMiscFilesUpgrade write FMiscFilesUpgrade default mfuAlwaysDownload;
    property VersionControl: TauAutoUpgraderVersionControl read FVersionControl
      write FVersionControl default byDate;
    property VersionDate: String read FVersionDate write FVersionDate;
    property VersionDateAutoSet: Boolean read FVersionDateAutoSet
      write SetVersionDateAutoSet; // NO DEFAULT!!!
    property VersionNumber: String read FVersionNumber write FVersionNumber;
    property ShowMessages: TauAutoUpgraderShowMessages read FShowMessages
      write FShowMessages default [mAskUpgrade, mConnLost, mLostFile,
      mPasswordRequest];
    property Wizard: TauAutoUpgraderWizard read FWizard write FWizard;
    property RequireHTTPS: Boolean read FRequireHTTPS write FRequireHTTPS
      default True;
    property AllowInsecureHTTP: Boolean read FAllowInsecureHTTP
      write FAllowInsecureHTTP default False;
    property RequireFileHash: Boolean read FRequireFileHash
      write FRequireFileHash default False;
    property RestrictTargetPaths: Boolean read FRestrictTargetPaths
      write FRestrictTargetPaths default True;
    property AllowedInstallDirs: TStrings read FAllowedInstallDirs
      write SetAllowedInstallDirs;
    property RollbackEnabled: Boolean read FRollbackEnabled
      write FRollbackEnabled default True;
    property BackupExtension: String read FBackupExtension
      write FBackupExtension;

    // events
    property OnBeginUpgrade: TAUBeginUpgradeEvent read FOnBeginUpgrade
      write FOnBeginUpgrade;
    property OnEndUpgrade: TAUEndUpgradeEvent read FOnEndUpgrade
      write FOnEndUpgrade;
    property OnLaterUpgrade: TNotifyEvent read FOnLaterUpgrade
      write FOnLaterUpgrade;
    property OnProgress: TAUProgressEvent read FOnProgress write FOnProgress;
    property OnFileStart: TAUFileStartEvent read FOnFileStart
      write FOnFileStart;
    property OnFileDone: TAUFileDoneEvent read FOnFileDone write FOnFileDone;
    property OnDoOwnCloseAppMethod: TNotifyEvent read FOnDoOwnCloseAppMethod
      write FOnDoOwnCloseAppMethod;
    property OnAfterRestart: TNotifyEvent read FOnAfterRestart
      write FOnAfterRestart;
    property OnSecurityError: TNotifyEvent read FOnSecurityError
      write FOnSecurityError;

    // error events
    property OnAborted: TNotifyEvent read FOnAborted write FOnAborted;
    // this is not the same as OnAborted in HTTP!
    property OnConnLost: TNotifyEvent read FOnConnLost write FOnConnLost;
    property OnHostUnreachable: TAUHostUnreachableEvent read FOnHostUnreachable
      write FOnHostUnreachable;
    property OnNoUpdateAvailable: TNotifyEvent read FOnNoUpdateAvailable
      write FOnNoUpdateAvailable;
    property OnNoInfoFile: TNotifyEvent read FOnNoInfoFile write FOnNoInfoFile;
    property OnLostFile: TAULostFileEvent read FOnLostFile write FOnLostFile;
    property OnPasswordRequest: TauHTTPPasswordRequestEvent
      read FOnPasswordRequest write FOnPasswordRequest;
  end;

function AUDateToDate(const AUDate: String): TDateTime;
function DateToAUDate(const Date: TDateTime): String;
function AULangStr(Ident: Integer): String;
function AUFmtLangStr(Ident: Integer; const Args: Array of const): String;

implementation

uses Forms, Consts, SysUtils,
  auAutoUpgraderUpgradeMsg, auAutoUpgraderWizard, auAutoUpgraderPassword;

const
  UpgraderModuleName = 'AUSECUPG';
  TMPExt = '.uTMP';
  AUDateFormat = 'MM"/"DD"/"YYYY';
  AFTER_UPGRADE = '/afterupgrade';

var
  LanguageID: Word = 0;
  UpgraderFileName: String; // "Upgrader.exe", see Initialization section

{$R auAutoUpgrader.res}
{$R auAutoUpgraderLang.res}
{$R auSecureUpdater.res}

  { INTERNAL }
function AUDateToDate(const AUDate: String): TDateTime;
var
  p1, p2: Integer;
begin
  try
    p1 := Pos('/', AUDate);
    p2 := Pos('/', Copy(AUDate, p1 + 1, Length(AUDate) - p1)) + p1;

    Result := EncodeDate(StrToInt(Copy(AUDate, p2 + 1, Length(AUDate) - p2)),
      StrToInt(Copy(AUDate, 1, p1 - 1)),
      StrToInt(Copy(AUDate, p1 + 1, p2 - p1 - 1)));
  except
    Result := Date;
  end;
end;

function DateToAUDate(const Date: TDateTime): String;
begin
  Result := FormatDateTime(AUDateFormat, Date)
end;

{ public but for internal use routines }
function AULangStr(Ident: Integer): String;
begin
  Result := LoadStr(Ident + LanguageID);
end;

function AUFmtLangStr(Ident: Integer; const Args: Array of const): String;
begin
  Result := FmtLoadStr(Ident + LanguageID, Args);
end;

procedure AUAdvErrorBox(const ErrorStr: String; Icon: Integer);
begin
  Application.MessageBox(PChar(ErrorStr), PChar(AULangStr(auWizardTitle)),
    MB_OK or Icon);
end;

procedure AUErrorBox(ErrorID: Byte; Icon: Integer);
begin
  AUAdvErrorBox(AULangStr(ErrorID), Icon);
end;

function GetAutoLanguage: TauAutoUpgraderLanguage;
const

  LANG_AFRIKAANS = $36;
  LANG_BASQUE = $2D;
  LANG_CATALAN = $03;
  LANG_ESTONIAN = $25;
  LANG_INDONESIAN = $21;
  LANG_UKRAINIAN = $22;

  LANG_MALAY = $3E;
  PrimaryLanguages: Array [TauAutoUpgraderLanguage] of Integer = (0,
    LANG_ENGLISH, LANG_RUSSIAN, LANG_GERMAN, LANG_FRENCH, LANG_SPANISH,
    LANG_PORTUGUESE, LANG_PORTUGUESE, LANG_ITALIAN, LANG_DUTCH, LANG_DANISH,
    LANG_SWEDISH, LANG_FINNISH, LANG_ESTONIAN, LANG_UKRAINIAN, LANG_POLISH,
    LANG_CZECH, LANG_HUNGARIAN, LANG_ROMANIAN, LANG_CATALAN, LANG_BASQUE,
    LANG_AFRIKAANS, LANG_CHINESE, LANG_CHINESE, LANG_INDONESIAN, LANG_MALAY,
    LANG_ICELANDIC, LANG_TURKISH, LANG_NORWEGIAN, LANG_SLOVAK);
var
  tmpLang: TauAutoUpgraderLanguage;
  LangID, PrimaryLangID: Integer;
begin
  Result := wlEnglish;
  //
  LangID := GetSystemDefaultLangID;
  PrimaryLangID := LangID mod 1024;

  // portuguese standard or brazilian
  if PrimaryLangID = LANG_PORTUGUESE then
  begin
    if LangID div 1024 = SUBLANG_PORTUGUESE_BRAZILIAN then
      Result := wlPortugueseBrazilian
    else
      Result := wlPortuguese
  end
  else
    // chinese traditional or simplified
    if PrimaryLangID = LANG_CHINESE then
    begin
      if LangID div 1024 = SUBLANG_CHINESE_SIMPLIFIED then
        Result := wlChineseSimplified
      else
        Result := wlChineseTraditional
    end
    else // other languages
      for tmpLang := wlEnglish to High(TauAutoUpgraderLanguage) do
        if PrimaryLangID = PrimaryLanguages[tmpLang] then
        begin
          Result := tmpLang;
          Break;
        end;

  LanguageID := LanguageResEntryPoint + Pred(Byte(Result)) * 50;
end;

{ TauAutoUpgraderInfo }
constructor TauAutoUpgraderInfo.Create;
begin
  inherited;
  FFiles := TStringList.Create;
end;

destructor TauAutoUpgraderInfo.Destroy;
begin
  FFiles.Free;
  inherited;
end;

procedure TauAutoUpgraderInfo.SetFiles(const Value: TStrings);
begin
  FFiles.Assign(Value);
end;

{ TauAutoUpgraderWizard }
constructor TauAutoUpgraderWizard.Create(aOwner: TComponent);
begin
  inherited Create;
  FEnabled := True;
  FPicture := TPicture.Create;
  FStayOnTop := True;
end;

destructor TauAutoUpgraderWizard.Destroy;
begin
  FPicture.Free;
  inherited;
end;

procedure TauAutoUpgraderWizard.SetPicture(const Value: TPicture);
begin
  FPicture.Assign(Value);
end;

procedure TauAutoUpgraderWizard.SetLanguage(Value: TauAutoUpgraderLanguage);
begin
  if FLanguage <> Value then
  begin
    FLanguage := Value;
    if Value = wlAuto then
      GetAutoLanguage // set LanguageID
    else
      LanguageID := LanguageResEntryPoint + Pred(Byte(Value)) * 50;
  end;
end;

{ TauAutoUpgrader }
constructor TauAutoUpgrader.Create(aOwner: TComponent);
begin
  inherited;
  inherited OutputFileAttributes.Incomplete := [TFileAttribute.faTemporary,TFileAttribute.faHidden];
  inherited OutputFileAttributes.Complete := [TFileAttribute.faArchive];
  inherited OnHeaderInfo := HTTPHeaderInfo;
  inherited OnDone := HTTPDone;
  inherited OnDoneInterrupted := HTTPDoneInterrupted;
  inherited OnProgress := HTTPProgress;
  inherited OnConnLost := HTTPConnLost;
  inherited OnHTTPError := HTTPError;
  inherited OnHostUnreachable := HTTPHostUnreachable;
  inherited OnPasswordRequest := HTTPPasswordRequest;
  inherited OnRedirected := HTTPRedirected;

  // Deleting the Upgrader.exe which may remains from previous upgrade
  DeleteFile(UpgraderFileName);

  // preconfiguration
  FAutoCheckDelay := 10000; // 10 seconds
  FCacheOptions := [coReloadIfNoExpireInformation, coReloadUpdatedObjects,
    coCreateTempFilesIfCantCache];
  FInfoFile := TauAutoUpgraderInfo.Create;
  FInfoFileURL := HTTPPrefix;
  FRestartParams := AFTER_UPGRADE;
  FVersionDate := DateToAUDate(Date);
  FVersionDateAutoSet := True;
  FShowMessages := [mAskUpgrade, mConnLost, mLostFile, mPasswordRequest];
  FRequireHTTPS := True;
  FAllowInsecureHTTP := False;
  FRequireFileHash := False;
  FRestrictTargetPaths := True;
  FAllowedInstallDirs := TStringList.Create;
  FAllowedInstallDirs.Add(EXEDir);
  FRollbackEnabled := True;
  FBackupExtension := '.auBackup';
  FWizard := TauAutoUpgraderWizard.Create(Self);
  FWizard.Language := wlAuto;

  // list of files to upgrade
  FDownloadQueue := TauStringList.Create;
  FExpectedHashes := TauStringList.Create;

  // handle for timer (used when AutoCheck = True)

  FHandle := AllocateHWnd(WndProc);

end;

destructor TauAutoUpgrader.Destroy;
begin
  // kill timer and deallocate handle
  AutoCheck := False;

  DeallocateHWnd(FHandle);


  // DeleteTemporaryFiles;

  FExpectedHashes.Free;
  FDownloadQueue.Free; // files queue list
  FAllowedInstallDirs.Free;
  FWizard.Free; // wizard persistent structure
  FInfoFile.Free; // info-file persistent structure

  inherited;
end;

procedure TauAutoUpgrader.Loaded;
begin
  inherited;
  if Assigned(FOnAfterRestart) and (ParamStr(1) = FRestartParams) then
    FOnAfterRestart(Self);
end;

procedure TauAutoUpgrader.WndProc(var Message: TMessage);
begin
  with Message do
    if (Msg = WM_TIMER) and (wParam = 1) then
      try
        if IsOnline and FAutoCheck then
        begin
          FAutoCheckDone := True;
          UpdateTimer;
          CheckUpdate(False);
          FIsAutoCheck := True;
        end;
      except
        Application.HandleException(Self);
      end
    else if Msg = WM_QUERYENDSESSION then
      Result := 1 // Correct shutdown
    else
      Result := DefWindowProc(FHandle, Msg, wParam, lParam);
end;

{ properties }
procedure TauAutoUpgrader.SetAutoCheck(Value: Boolean);
begin
  if FAutoCheck <> Value then
  begin
    FAutoCheck := Value;
    UpdateTimer;
  end;
end;

procedure TauAutoUpgrader.SetQueryInfoStage(Value: Boolean);
begin
  FQueryInfoStage := Value;
  if Value then
    inherited CacheOptions := FCacheOptions + [coPragmaNoCache]
    // never retreive Info-file from Proxy's cache
  else
    inherited CacheOptions := FCacheOptions;
end;

procedure TauAutoUpgrader.SetRestartParams(const Value: String);
begin
  if FRestartParams <> Value then
  begin
    FRestartParams := Value;
    if FRestartParams = '' then
      FRestartParams := ' ';
  end;
end;

procedure TauAutoUpgrader.SetVersionDateAutoSet(Value: Boolean);
begin
  FVersionDateAutoSet := Value;
  if Value and (csDesigning in ComponentState) then
    FVersionDate := DateToAUDate(Date);
end;

procedure TauAutoUpgrader.SetAllowedInstallDirs(const Value: TStrings);
begin
  FAllowedInstallDirs.Assign(Value);
end;

function TauAutoUpgrader.IsDefaultParams: Boolean;
begin
  Result := FRestartParams <> AFTER_UPGRADE;
end;

function TauAutoUpgrader.SecurityError(const ErrorMessage: String): Boolean;
begin
  FLastSecurityError := ErrorMessage;
  Result := False;

  if Assigned(FOnSecurityError) then
    FOnSecurityError(Self)
  else if not FIsAutoCheck then
    AUAdvErrorBox(ErrorMessage, MB_ICONSTOP);
end;

function TauAutoUpgrader.CheckURLSecurity(const AURL: String): Boolean;
var
  Protocol, HostName, URLPath, Username, Password, ExtraInfo: String;
  Port: Word;
begin
  Result := True;
  if AURL = '' then
    Exit;

  if not auHTTP.ParseURL(AURL, Protocol, HostName, URLPath, Username, Password,
    ExtraInfo, Port) then
    Exit(SecurityError('Invalid update URL: ' + AURL));

  Protocol := LowerCase(Protocol);
  if Protocol = 'https' then
    Exit;

  if (Protocol = 'http') and FAllowInsecureHTTP then
    Exit;

  if FRequireHTTPS then
    Exit(SecurityError('Insecure update URL is blocked: ' + AURL));
end;

function TauAutoUpgrader.CheckTargetPathSecurity(const FileName: String): Boolean;
var
  I: Integer;
  TargetPath, BasePath: String;
begin
  Result := True;
  if not FRestrictTargetPaths then
    Exit;

  TargetPath := IncludeTrailingPathDelimiter(ExpandFileName(ExtractFilePath(FileName)));
  for I := 0 to FAllowedInstallDirs.Count - 1 do
  begin
    BasePath := IncludeTrailingPathDelimiter(ExpandFileName(FAllowedInstallDirs[I]));
    if SameText(Copy(TargetPath, 1, Length(BasePath)), BasePath) then
      Exit;
  end;

  Result := SecurityError('Update target path is not allowed: ' + FileName);
end;

function TauAutoUpgrader.CheckDownloadedFileHash: Boolean;
var
  ExpectedHash, ActualHash: String;
begin
  Result := True;
  if FQueryInfoStage or (FCurrentFileIndex < 0) or
    (FCurrentFileIndex >= FExpectedHashes.Count) then
    Exit;

  ExpectedHash := Trim(FExpectedHashes[FCurrentFileIndex]);
  if ExpectedHash = '' then
  begin
    if FRequireFileHash then
      Result := SecurityError('Missing SHA256 hash for downloaded file: ' + URL);
    Exit;
  end;

  ActualHash := THashSHA2.GetHashStringFromFile(FCurrentFileName);
  Result := SameText(ExpectedHash, ActualHash);
  if not Result then
    SecurityError('SHA256 hash mismatch for downloaded file: ' + URL);
end;

function TauAutoUpgrader.CreateBackupFiles: Boolean;
var
  I: Integer;
  TargetFile, BackupFile: String;
begin
  Result := True;
  if not FRollbackEnabled then
    Exit;

  for I := 0 to FDownloadQueue.Count - 1 do
  begin
    TargetFile := FDownloadQueue.Values[I];
    if TargetFile = '' then
      Continue;

    if not CheckTargetPathSecurity(TargetFile) then
      Exit(False);

    if not FileExists(TargetFile) then
      Continue;

    BackupFile := TargetFile + FBackupExtension;
    try
      if FileExists(BackupFile) then
        DeleteFile(PChar(BackupFile));
      TFile.Copy(TargetFile, BackupFile, True);
    except
      on E: Exception do
        Exit(SecurityError('Cannot create update backup: ' + TargetFile +
          ' (' + E.Message + ')'));
    end;
  end;
end;

function TauAutoUpgrader.RestoreBackupFiles: Boolean;
var
  I: Integer;
  TargetFile, BackupFile: String;
begin
  Result := True;
  for I := 0 to FDownloadQueue.Count - 1 do
  begin
    TargetFile := FDownloadQueue.Values[I];
    if TargetFile = '' then
      Continue;

    BackupFile := TargetFile + FBackupExtension;
    if not FileExists(BackupFile) then
      Continue;

    try
      if FileExists(TargetFile) then
        DeleteFile(PChar(TargetFile));
      TFile.Move(BackupFile, TargetFile);
    except
      on E: Exception do
        Exit(SecurityError('Cannot restore update backup: ' + TargetFile +
          ' (' + E.Message + ')'));
    end;
  end;
end;

procedure TauAutoUpgrader.DeleteBackupFiles;
var
  I: Integer;
  BackupFile: String;
begin
  for I := 0 to FDownloadQueue.Count - 1 do
  begin
    if FDownloadQueue.Values[I] = '' then
      Continue;

    BackupFile := FDownloadQueue.Values[I] + FBackupExtension;
    if FileExists(BackupFile) then
      DeleteFile(PChar(BackupFile));
  end;
end;

function TauAutoUpgrader.CheckUpdate(JustCheckIsUpdateAvailable
  : Boolean = False): Boolean;
// Check InfoURL for update. Returns True if update available and CanUpdate specified in OnBeginUpdate event handler
begin
  if JustCheckIsUpdateAvailable then
    FJustCheckButDontUpgrade := True;
  try
    FAborted := False;
    FIsAutoCheck := False;
    if not ThreadBusy then
    begin
      if not CheckURLSecurity(FInfoFileURL) then
      begin
        if Assigned(FOnNoInfoFile) then
          FOnNoInfoFile(Self);
        Exit(False);
      end;

      QInfoStage := True;
      URL := FInfoFileURL;
      FLastRequestURL := URL;
      FLastRedirectURL := '';
      FLastHTTPStatusCode := 0;
      OutputFileName := '';
      // READ THE INFO-FILE
      Read;
    end;
    if JustCheckIsUpdateAvailable then
      Wait(FWaitHandle, INFINITE, True);
  finally
    FJustCheckButDontUpgrade := False;
  end;
  Result := FCanUpgrade;
end;

procedure TauAutoUpgrader.Abort(Imediately: Boolean = False);
begin
  FAborted := True;
  SafeTerminate(Imediately);
  // stop awaiting, close all handles / wizards. terminate all processes
  DeleteTemporaryFiles; // JH6
  if Assigned(FOnAborted) then
    FOnAborted(Self);
end;

procedure TauAutoUpgrader.RestartApplication(const Params: String = '');
begin
  if not FUpdatesReady then
    DeleteTemporaryFiles;

  if Params = '' then
    Relaunch(FRestartParams + Char(Byte(FUpdateMethod) + Byte('0')))
  else
    Relaunch(Params);
end;

{ acHTTP events }
procedure TauAutoUpgrader.HTTPHeaderInfo(Sender: TObject; ErrorCode: Integer;
  const RawHeadersCRLF, ContentType, ContentLanguage, ContentEncoding: String;
  ContentLength: Integer; const Location: String;
  const Date, LastModified, Expires: TDateTime; const ETag: String;
  var ContinueDownload: Boolean);
var
  LocalFileName: String;
begin
  FLastHTTPStatusCode := ErrorCode;
  if Location <> '' then
    FLastRedirectURL := Location;

  if FQueryInfoStage then
    Exit;
  FCurrentFileTime := LastModified;

  if Assigned(WizardForm) then
    WizardForm.LFileSize.Caption := AUFmtLangStr(auFileSize,
      [ContentLength / 1024]);

  if (FMiscFilesUpgrade = mfuOnlyIfSizeDifferent) and (ContentLength <> 0) and
    (FDownloadQueue.Count > 1) then
  begin
    LocalFileName := Copy(FCurrentFileName, 1, Length(FCurrentFileName) -
      Length(TMPExt));
    if (UpperCase(ExtractFileName(LocalFileName)) <>
      UpperCase(ExtractFileName(EXEName))) and FileExists(LocalFileName) then
      ContinueDownload := ExtractFileSize(LocalFileName) <> ContentLength;
  end;

  if Assigned(FOnFileStart) then
    FOnFileStart(Self, URL, ContentLength, LastModified, ContinueDownload);
end;

procedure TauAutoUpgrader.HTTPDone(Sender: TObject; const ContentType: String;
  FileSize: Integer; Stream: TStream);
  function IsValidFileTimeValue(const Value: TDateTime): Boolean;
  var
    Year, Month, Day: Word;
  begin
    Result := False;
    if Value <= 0 then
      Exit;

    DecodeDate(Value, Year, Month, Day);
    Result := (Year >= 1980) and (Value < Now + 2);
  end;
begin
  if FQueryInfoStage then
    ParseInfoFile(Stream)
  else
  begin
    if not CheckDownloadedFileHash then
    begin
      DeleteFile(FCurrentFileName);
      Abort(False);
      Exit;
    end;

    if IsValidFileTimeValue(FCurrentFileTime) then
      SetFileTimes(FCurrentFileName, -1, FCurrentFileTime, -1);

    if Assigned(FOnFileDone) then
      FOnFileDone(Self, FCurrentFileName);

    DoUpgrade(False); // reading next file (if exists)
  end;
end;

procedure TauAutoUpgrader.HTTPDoneInterrupted(Sender: TObject);
begin
  DoUpgrade(False); // reading next file (if exists)
end;

procedure TauAutoUpgrader.HTTPProgress(Sender: TObject;
  const ContentType: String; FileSize, BytesRead, ElapsedTime, EstimatedTimeLeft
  : Integer; PercentsDone: Byte; TransferRate: Single; Stream: TStream);
var
  TotalPercentsDone: Byte;
begin
  if FQueryInfoStage then
    Exit;

  TotalPercentsDone := PercentsOf(FDownloadQueue.Count, FCurrentFileIndex) +
    PercentsDone div FDownloadQueue.Count;

  if Assigned(FOnProgress) then
    FOnProgress(Self, URL, FileSize, BytesRead, ElapsedTime, EstimatedTimeLeft,
      PercentsDone, TotalPercentsDone, TransferRate);

  if Assigned(WizardForm) then
    with WizardForm do
    begin
      ProgressCurrentFile.Position := PercentsDone;
      ProgressAllFiles.Position := TotalPercentsDone;

      LTransferRate.Caption := AUFmtLangStr(auTransferRate, [TransferRate]);
      LEstimatedTime.Caption := AUFmtLangStr(auEstimatedTime,
        [EstimatedTimeLeft div 60 div 60, EstimatedTimeLeft div 60 mod 60,
        EstimatedTimeLeft mod 60]);
    end;
end;

procedure TauAutoUpgrader.HTTPConnLost(Sender: TObject;
  const ContentType: String; FileSize, BytesRead: Integer; Stream: TStream);
begin
  if Assigned(FOnConnLost) then
    FOnConnLost(Self);

  if mConnLost in FShowMessages then
    AUErrorBox(auConnectionLost, MB_ICONSTOP);

  SafeTerminate(False);
end;

procedure TauAutoUpgrader.HTTPError(Sender: TObject; ErrorCode: Integer;
  Stream: TStream);
var
  ContinueUpgrade: Boolean;
begin
  FLastHTTPStatusCode := ErrorCode;

  if FQueryInfoStage then
  begin
    StopWait(FWaitHandle); // stop Wait at CheckUpdateAndWaitResult

    if Assigned(FOnNoInfoFile) then
      FOnNoInfoFile(Self);

    if mNoInfoFile in FShowMessages then
      AUErrorBox(auNoInfoFile, MB_ICONSTOP);
  end
  else
  begin
    ContinueUpgrade := False;

    if Assigned(FOnLostFile) then
      FOnLostFile(Self, URL, ErrorCode, ContinueUpgrade);

    if mLostFile in FShowMessages then
      ContinueUpgrade := Application.MessageBox
        (PChar(AUFmtLangStr(auLostFile, [FileName])),
        PChar(AULangStr(auError) + ' #' + IntToStr(ErrorCode)),
        MB_YESNO or MB_ICONWARNING or MB_SYSTEMMODAL) = ID_YES;

    if ContinueUpgrade then
      DoUpgrade(False) // next file
    else
      Abort(False);
  end;
end;

procedure TauAutoUpgrader.HTTPHostUnreachable(Sender: TObject);
var
  DisplayURL: String;
  ErrorText: String;
begin
  if Assigned(FOnHostUnreachable) then
    FOnHostUnreachable(Self, URL, Hostname);

  if FIsAutoCheck then
  begin
    FAutoCheckDone := False;
    UpdateTimer;
  end
  else if (mHostUnreachable in FShowMessages) then
  begin
    DisplayURL := URL;
    if DisplayURL = '' then
      DisplayURL := Hostname;
    ErrorText := AUFmtLangStr(auHostUnreachable, [DisplayURL]);
    if LastInternetErrorCode <> 0 then
      ErrorText := ErrorText + CRLF + CRLF + 'WinINet error ' +
        IntToStr(LastInternetErrorCode) + ': ' + LastInternetErrorMessage;
    AUAdvErrorBox(ErrorText, MB_ICONSTOP);
  end;

  SafeTerminate(False);
end;

procedure TauAutoUpgrader.HTTPRedirected(Sender: TObject; const NewURL: String);
begin
  FLastRedirectURL := NewURL;
end;

procedure TauAutoUpgrader.HTTPPasswordRequest(Sender: TObject;
  const Realm: String; var TryAgain: Boolean);
begin
  if Assigned(FOnPasswordRequest) then
    FOnPasswordRequest(Self, Realm, TryAgain);

  if not TryAgain and (mPasswordRequest in FShowMessages) then
  begin
    TryAgain := ShowPasswordBox(Self, FileName);
    if not TryAgain then
      Abort(False);
  end;
end;

// internal subroutines
procedure TauAutoUpgrader.ParseInfoFile(Stream: TStream);
var
  I: Integer;

  // pst:PByteArray;
  pst: Tstringstream;
  // aaa:ansistring;
  InfoFile, St, MsgText: String;

  // ParseStr is mostly internal routine. Used in AutoUpgrader to retrieve value in the Info-file after '='.
  // I.e: if the info file contains the following line:
  // #version=1.0
  // Then result of ParseStr(InfoFile, 'version', False) will be version number (1.0)
  // If LongStr is True, then it is expected that string after '=' is more than one line and it is
  // taken in braces '{}'.
  function ParseStr(const Str, SubStr: String; LongStr: Boolean = False;
    const DefValue: String = ''): String;
  var
    I: Integer;
  begin
    Result := LowerCase(SubStr + '=');
    if LongStr then
      Result := Result + '{';
    I := Pos(Result, LowerCase(Str));
    if I <> 0 then
    begin
      Inc(I, Length(Result));
      Result := Copy(Str, I, Length(Str) - Succ(I));
      if Result <> '' then
      begin
        for I := 1 to Length(Result) do
          if (LongStr and (Result[I] = '}')) or
            (not LongStr and (Result[I] < #32)) then
            Break;

        Result := Copy(Result, 1, Pred(I));
      end
    end
    else
      Result := '';

    if (Result = '') and (DefValue <> '') then
      Result := DefValue;

  end;

  function IsUpdateAvailable: Boolean;
  begin
    if FVersionControl = byNumber then
      Result := VersionCheck(ParseStr(InfoFile, '#version', False),
        VersionNumber) > 0
    else
      Result := AUDateToDate(ParseStr(InfoFile, '#date', False)) >
        AUDateToDate(FVersionDate);
  end;

begin
  // by xalion

  pst := Tstringstream.Create;
  pst.CopyFrom(Stream, Stream.Size);
  InfoFile := pst.DataString;
  pst.Free;
  // SetLength(InfoFile, Stream.Size);
  // Stream.Read(InfoFile[1], Stream.Size);

  // retrieving the files to upgrade (#urlX)

  FDownloadQueue.Clear;
  FExpectedHashes.Clear;
  St := ParseStr(InfoFile, '#url', False);
  if St <> '' then
  begin
    FDownloadQueue.Add(St);
    FExpectedHashes.Add(ParseStr(InfoFile, '#sha256', False));
  end;
  St := ParseStr(InfoFile, '#url0', False);
  if St <> '' then
  begin
    FDownloadQueue.Add(St);
    FExpectedHashes.Add(ParseStr(InfoFile, '#sha2560', False));
  end;
  I := FDownloadQueue.Count;
  repeat
    Inc(I);
    St := ParseStr(InfoFile, '#url' + IntToStr(I), False);
    if St = '' then
      Break;
    FDownloadQueue.Add(St);
    FExpectedHashes.Add(ParseStr(InfoFile, '#sha256' + IntToStr(I), False));
  until False;

  if FRequireFileHash then
    for I := 0 to FDownloadQueue.Count - 1 do
      if Trim(FExpectedHashes[I]) = '' then
      begin
        SecurityError('Missing SHA256 hash for update file: ' +
          FDownloadQueue.Names[I]);
        StopWait(FWaitHandle);
        Exit;
      end;

  // if we need upgrade
  if IsUpdateAvailable and (FDownloadQueue.Count <> 0) then
  begin
    FCanUpgrade := True;

    MsgText := ParseStr(InfoFile, '#message', True); // LongStr

    // upgrade method
    FUpdateMethod := umSelfUpgrade; // default
    St := ParseStr(InfoFile, '#method', False);
    if St <> '' then
      case St[1] of
        '1':
          FUpdateMethod := umUseExternalSetup;
        '2':
          FUpdateMethod := umRedirectToURL;
      end;

    if Assigned(FOnBeginUpgrade) then
      FOnBeginUpgrade(Self, MsgText, FUpdateMethod, FDownloadQueue,
        FCanUpgrade);

    if not FJustCheckButDontUpgrade then
      if FCanUpgrade and (not(mAskUpgrade in FShowMessages) or
        ShowUpgradeBox(MsgText)) then
        if FUpdateMethod = umRedirectToURL then
          OpenURL(FDownloadQueue[0], True)
        else
          DoUpgrade(True)
      else if Assigned(FOnLaterUpgrade) then
        FOnLaterUpgrade(Self);
  end
  else
  begin
    if Assigned(FOnNoUpdateAvailable) then
      FOnNoUpdateAvailable(Self);

    if not FIsAutoCheck and (mNoUpdateAvailable in FShowMessages) then
      AUErrorBox(auNoUpdate, MB_ICONINFORMATION);
  end;

  StopWait(FWaitHandle);
end;

procedure TauAutoUpgrader.DoUpgrade(FirstFile: Boolean);
var
  St: String;
  RestartImediately: Boolean;
begin
  if FirstFile then // if first file then displaying the Wizard
  begin
    QInfoStage := False;
    FCurrentFileIndex := 0;
    if FWizard.Enabled then
      ShowAutoUpgraderWizard(Self);
  end
  else
    Inc(FCurrentFileIndex);

  if FCurrentFileIndex < FDownloadQueue.Count then
  begin
    FCurrentFileName := FDownloadQueue.Names[FCurrentFileIndex];

    if Assigned(WizardForm) then
      with WizardForm do
      begin
        FileURL.Text := FCurrentFileName;
        AllDownloading.Caption := AUFmtLangStr(auDownloadingOf,
          [FCurrentFileIndex + 1, FDownloadQueue.Count]);
      end;

    URL := FCurrentFileName;
    FLastRequestURL := URL;
    FLastRedirectURL := '';
    FLastHTTPStatusCode := 0;
    if not CheckURLSecurity(URL) then
    begin
      Abort(False);
      Exit;
    end;

    // now retrieve local location
    FCurrentFileName := FDownloadQueue.Values[FCurrentFileIndex];
    if FCurrentFileName = '' then
    begin
      FCurrentFileName := EXEDir + URLToFileName(URL);
      FDownloadQueue.Values[FCurrentFileIndex] := FCurrentFileName;
    end
    else
    begin
      FCurrentFileName := ExpandToRealPath(FCurrentFileName, True);
      St := ExtractFilePath(FCurrentFileName);
      if St = '' then
        FCurrentFileName := EXEDir + FCurrentFileName
      else
        //CreateDirectory(St);

        TDirectory.CreateDirectory(st);
      // recursively create the directory tree if it's not exists
      FDownloadQueue.Values[FCurrentFileIndex] := FCurrentFileName;

        TDirectory.CreateDirectory(ExtractFilePath(FCurrentFileName));
      //CreateDirectory(ExtractFilePath(FCurrentFileName));
      // recursively create the directory tree if it's not exists
    end;

    if not CheckTargetPathSecurity(FCurrentFileName) then
    begin
      Abort(False);
      Exit;
    end;

    // convert to temporary/output filename
    FCurrentFileName := FCurrentFileName + TMPExt;
    OutputFileName := FCurrentFileName;
    // DOWNLOAD IT!
    ReleaseHTTPStream;
    Read;
  end
  else
  begin
    if Assigned(WizardForm) then
      with WizardForm do
      begin
        Finish; // show "Finish" messages
        Wait(FWaitHandle, INFINITE, True);
        if FAborted then
          Exit;
      end;

    FUpdatesReady := True;
    RestartImediately := True;
    if Assigned(FOnEndUpgrade) then
      FOnEndUpgrade(Self, RestartImediately);

    if RestartImediately then
    // Relaunch the application with following parameters
      RestartApplication('');
  end;
end;

procedure TauAutoUpgrader.SafeTerminate(Imediately: Boolean {$IFDEF D4} = False
  {$ENDIF});
begin
  StopWait(FWaitHandle);
  // stop Wait at CheckUpdateAndWaitResult OR in Finish page of Wizard

  // stop HTTP sessions
  inherited Abort(False, Imediately);

  // close all forms
  if WizardForm <> nil then
  begin
    WizardForm.Free;
    WizardForm := nil;
  end;
end;

procedure TauAutoUpgrader.Relaunch(const ParamStr: String);
var
  Dummy: DWord;
  MS: TMemoryStream;
  FileHandle: Thandle;
  si: STARTUPINFO;
  pi: PROCESS_INFORMATION;
  CommandLine, WorkingDir: String;

begin
  if not CreateBackupFiles then
    Exit;

  fillmemory(@si, sizeof(si), 0);
  fillmemory(@pi, sizeof(pi), 0);

  // writting Upgrader.exe (self upgrading module)
  FileHandle := CreateFile(PChar(UpgraderFileName), GENERIC_WRITE,
    FILE_SHARE_READ or FILE_SHARE_WRITE, nil, CREATE_ALWAYS,
    FILE_ATTRIBUTE_TEMPORARY, 0);
  if FileHandle <> INVALID_HANDLE_VALUE then
  begin
    MS := TMemoryStream.Create;
    try
      LoadResourceToStream(hInstance, UpgraderModuleName,
        UpgraderModuleName, MS);
      WriteFile(FileHandle, MS.Memory^, MS.Size, Dummy, nil);
    finally
      MS.Free;
    end;
    CloseHandle(FileHandle);
  end;

  // writting UpgraderQueue.txt (if necessary and some files required to be replaced outside of main application folder)
  FDownloadQueue.WriteValuesToFile(Tpath.GetTemppath + 'UpgraderQueue.txt');
  // start self-upgrading mechanism


  // aaa:=UpgraderFileName + ' ' + EXEName + ' +' + ParamStr;


  // WinExec(PansiChar(aaa), SW_SHOWNORMAL);

  CommandLine := '"' + UpgraderFileName + '" "' + EXEName + '" +' + ParamStr;
  WorkingDir := ExtractFilePath(UpgraderFileName);

  CreateProcess(PChar(UpgraderFileName), // module name
    PChar(CommandLine), // Command line
    nil, // Process handle not inheritable
    nil, // Thread handle not inheritable
    False, // Set handle inheritance to FALSE
    0, // No creation flags
    nil, // Use parent's environment block
    PChar(WorkingDir), // Use upgrader's starting directory
    si, // Pointer to STARTUPINFO structure
    pi); // Pointer to PROCESS_INFORMATION structure

  FRestarting := True;
  if Assigned(FOnDoOwnCloseAppMethod) then
    FOnDoOwnCloseAppMethod(Self)
  else
    ShutdownApplication;
end;

procedure TauAutoUpgrader.UpdateTimer;
begin
  if not(csDesigning in ComponentState) then
  begin
    KillTimer(FHandle, 1);
    if FAutoCheck and not FAutoCheckDone and (FAutoCheckDelay > 0) then
      if SetTimer(FHandle, 1, FAutoCheckDelay, nil) = 0 then
      // check every N seconds
        /// {$IFNDEF D3}
        // raise EOutOfResources.CreateRes(SNoTimers);
        // {$ELSE}
        raise EOutOfResources.Create(SNoTimers);
    // {$ENDIF}
  end;
end;

procedure TauAutoUpgrader.DeleteTemporaryFiles;
var
  FindHandle: THandle;
  FindData: TWin32FindData;
begin
  FindHandle := FindFirstFile(PChar(EXEDir + '*' + TMPExt), FindData);
  if FindHandle <> INVALID_HANDLE_VALUE then
  begin
    repeat
      DeleteFile(PChar(EXEDir + FindData.cFileName));
    until not FindNextFile(FindHandle, FindData);
    winapi.Windows.FindClose(FindHandle);
  end;
end;

initialization

GetAutoLanguage;
UpgraderFileName := Tpath.GetTempPath + 'Upgrader4.exe'; // v4x

end.
