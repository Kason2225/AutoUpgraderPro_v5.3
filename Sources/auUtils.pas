{ *******************************************************************************

  AutoUpgrader Professional
  FILE: auUtils.pas - Various routines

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
unit auUtils;

interface

uses winapi.Windows,  System.Classes,  System.StrUtils,  System.sysutils,system.ioUtils;

var
  EXEDir, EXEName: String; // contains path to current EXE

type
  TauSystemDirectory = (sdCurrentDir, sdDesktop, sdMyDocuments, sdMyPictures,
    sdAppData, sdProgramFiles, sdWindowsDir, sdSystemDir, sdTempDir, sdHelpDir,
    sdMediaDir, sdCursorsDir, sdNone);

  { Whether Internet connection active }
function IsOnline: Boolean;
{ Calculates percents. (Result = Round(Part * 100 / Entire)) }
function PercentsOf(Entire, Part: Extended): Byte;
{ Returns executable file by specified extension }
function GetExecutableByExtension(const Extension: String): String;
{ Opens the specified URL address. In current or new window }
procedure OpenURL(URL: String; InNewWindow: Boolean);
{ returns path to Temporary directory }
//function GetTempDir: String;
{ returns path to System directory }
function GetSystemDir: String;
{ returns path to Windows directory }
function GetWindowsDir: String;
{ returns path to a directory by value specified in TacSystemDirectory parameter }
//function GetSysDir(Dir: TauSystemDirectory): String;
{ Creates the directory tree }
//procedure CreateDirectory(const DirName: String);
{ Determinates wether the directory exists }
//function IsDirectoryExists(const DirName: String): Boolean;


{ Expands a path which contains keywords like
  %programfiles%, %windows%, %system%, %temp%, %desktop%, %mydocuments%, %mypictures%, %samples%,
  %help%, %media%, %cursors%, %appdata%
  to real path. For example, line
  %programfiles%\My Application\MyExe.exe could be converted to
  C:\Program Files\My Application\MyExe.exe, or
  %SYSTEMDIR%\mydll.dll could be converted to
  C:\WinNT\system32\mydll.dll }
function ExpandToRealPath(const Path: String; AddCurrentPathAsRoot: Boolean
  {$IFDEF D4} = True {$ENDIF}): String;
{ True if OS is Windows Vista or higher }
function IsVista: Boolean;

{ Performs "base64" encoding for the strings (size can be up to 2GB)
  return value -- encoded string }
function Base64Encode(const Value: String): String;
{ generates the boundary for multipart data }
function GenerateAttachBoundary(Salt: Char): String;
{ returns MIME-type by file extension }
function GetMIMEType(EXT: String): String;

{ SIMPLE REGISTRY UTILITIES }
{ Whether the key exists in Registry }
//function IsRegKeyExists(const KeyName: String; RootKey: hKey=HKEY_CURRENT_USER): Boolean;
{ Whether the value exists in Registry }
//function IsRegValueExists(const KeyName, ValueName: String; RootKey: hKey= HKEY_CURRENT_USER): Boolean;
{ Retreives string from Registry. Returns True if the "KeyName" exists or False otherwise }
//function RegGetStr(const KeyName, ValueName: String; var Str: String;RootKey: hKey= HKEY_CURRENT_USER): Boolean;
{ Read string from Registry. Returns empty string if failed }
 function RegReadStr(const KeyName, ValueName: String; RootKey: hKey=HKEY_CURRENT_USER): String;
{ Write string to Registry }
//procedure RegWriteStr(const KeyName, ValueName, Value: String; RootKey: hKey=HKEY_CURRENT_USER);
{ Write string to Registry, to both CURRENT_USER and LOCAL_MACHINE }
//procedure RegWriteStrCULM(const KeyName, ValueName, Value: String);
{ Read integer value from Registry. You can specify default value if the key doesn't exists. }
//function RegReadInt(const KeyName, ValueName: String; DefaultValue: Integer=0; RootKey: hKey= HKEY_CURRENT_USER): LongInt;
{ Write integer value to Registry }
//procedure RegWriteInt(const KeyName, ValueName: String; Value: Integer;RootKey: hKey= HKEY_CURRENT_USER);
{ Write integer value to Registry, to both CURRENT_USER and LOCAL_MACHINE }
//procedure RegWriteIntCULM(const KeyName, ValueName: String; Value: Integer);
{ Read boolean value from Registry. You can specify default value if the key doesn't exists. }
//function RegReadBool(const KeyName, ValueName: String; DefaultValue: Boolean= False; RootKey: hKey= HKEY_CURRENT_USER): Boolean;
{ Write boolean value to Registry }
//procedure RegWriteBool(const KeyName, ValueName: String; Value: Boolean;RootKey: hKey= HKEY_CURRENT_USER);
{ Read DateTime value from registry }
//f//unction RegReadDateTime(const KeyName, ValueName: String;const DefaultValue:TDateTime= 0; RootKey: hKey= HKEY_CURRENT_USER): TDateTime;
{ Write DateTime value to registry }
//procedure RegWriteDateTime(const KeyName, ValueName: String; const Value: TDateTime; RootKey: hKey= HKEY_CURRENT_USER);
{ Deletes value from Registry }
//procedure RegEraseValue(const KeyName, ValueName: String; RootKey: hKey= HKEY_CURRENT_USER);
//{ Deletes value from Registry, from both CURRENT_USER and LOCAL_MACHINE }
//procedure RegEraseValueCULM(const KeyName, ValueName: String);
{ Deletes the registry key and all its subkeys }
//procedure RegEraseKey(const KeyName: String; const RootKey: hKey= HKEY_CURRENT_USER; DeleteAllSubkeys: Boolean= True);
{ Deletes the registry key and all its subkeys, from both CURRENT_USER and LOCAL_MACHINE }
//procedure RegEraseKeyCULM(const KeyName: String; DeleteAllSubkeys: Boolean= True);
{ Returns the number of values in a key }
//function RegGetValuesCount(const KeyName: String; RootKey: hKey= HKEY_CURRENT_USER): DWord;
{ Enumerates Values and puts their names to StringList. Returns False if "KeyName" not exists. }
//function RegGetValueNames(const KeyName: String; Strings: TStrings;RootKey: hKey= HKEY_CURRENT_USER): Boolean;

{ STRING / FILENAME ROUTINES (check out AppControls.hlp for reference) }
type
  SetOfChar = Tsyscharset; // set of Char;
  TauSplitStrSide = (LEFT, RIGHT);
  TauSplitStrSides = set of TauSplitStrSide;
procedure SplitStr(SubStr, Str: String; var FirstPart, SecondPart: String;
  MainSide: TauSplitStrSide; LeaveSeparatorOn: TauSplitStrSides);
function LeftPart(const SubStr, Str: String): String;
function RightPart(const SubStr, Str: String): String;
function LeftPartR(const SubStr, Str: String): String;
function RightPartR(const SubStr, Str: String): String;
function MiddlePart(const SubStr1, SubStr2, Str: String): String;
function PosR(const SubStr, Str: String): Integer;
function PosRM(const Chars: SetOfChar; const Str: String): Integer;
function PosCase(const SubStr, Str: String; IgnoreCase: Boolean = True): Integer;

function IncludeLeadingBackslash(const St: String): String;
function ExcludeLeadingBackslash(const St: String): String;
function IncludeLeadingChar(const St: String; Ch: Char= '\'): String;
function ExcludeLeadingChar(const St: String; Ch: Char= '\'): String;
procedure SplitFilenameAndParams(var FileName, Params: String);

function ParseURL(URL: String; var Protocol, HostName, URLPath, Username,
  Password, ExtraInfo: String; var Port: Word): Boolean;
function URLToHostName(const URL: String): String;
function URLToFileName(const URL: String): String;
{ Compares text, including case sensitivity checking }
function CaseAnsiCompareText(const S1, S2: String; CaseSensitive: Boolean= True): Integer;

{ Compares two strings which contains version number.
  (i.e: compare "2.0.4.0" and "13.46.21.45").
  Returns:
  <0 if NewVersion < OldVersion
  =0 if NewVersion = OldVersion
  >0 if NewVersion > OldVersion
  Modifications: If some section of version number contains
  characters (i.e: "1.02b"), the section will be compared as
  usual string with StrComp(). }
function VersionCheck(const NewVersion, OldVersion: String): ShortInt;

// DATE/TIME routines
{ converts GMT time to local time }
function GMTToLocalTime(GMTTime: TDateTime): TDateTime;
{ converts string representation of Internet date/time into TDateTime }
function InternetTimeToDateTime(InternetTime: String): TDateTime;
{ converts the date/time to FileTime record }
//function DateTimeToFileTime(Time: TDateTime): TFileTime;
{ converts the FileTime to Delphi-friendly TDateTime variable }
//function FileTimeToDateTime(Time: TFileTime): TDateTime;
{ Specifies the date/time for the file }
function SetFileTimes(const FileName: String; const Created: TDateTime= -1;
      Modified: TDateTime= -1; Accessed: TDateTime = -1): Boolean;

{ converts the two 32bit Integer to unisgned Extended (float) type }
//function Int2x32ToInt64(const IntHi, IntLo: DWord): LongLong;
{ Returns the file size by file name }
function ExtractFileSize(const FileName: String):int64;
{ Loads the resource to stream }
function LoadResourceToStream(Instance: hInst; ResName, ResType: PChar;
  Stream: TStream): Boolean;
{ close the application very quickly }
procedure ShutdownApplication;

{ initialize MS-style record. fill it with 0 and set struct size to first 4 bytes }
procedure InitMSRecord(var Rec; Size: Integer);

{ wait until StopWait will be called. The process will be suspended on that point which
  calls the Wait procedure, until StopWait will be called. After call of StopWait,
  the program will continue from next line. }
procedure Wait(var WaitHandle: THandle; Timeout:DWord=0; CheckApplicationTermination: Boolean= True );
{ stop awaiting of Wait procedure }
procedure StopWait(var WaitHandle: THandle);

{ reads string from stream. The length of output string is the size of stream minus current position of stream }
function StreamToString(Stream: TStream): String;

const
  CRLF = #13#10;
  D_CRLF = #13#10#13#10;
  HTTPPrefix = 'http://';

  FILE_ATTRIBUTE_COMPRESSED = $00000800;
  FILE_ATTRIBUTE_OFFLINE = $00001000;

type
  TDoubleWord = packed record
    case Integer of
      0:
        (LoWord, HiWord: Word);
      1:
        (DWord: DWord);
  end;

  { TauStringList }
  TauStringListNVSeparatorSide = (nvsLeft, nvsRight);

  TauStringList = class(TStringList)
  private
    FNVSeparator: String;
    FNVSeparatorMainSide: TauStringListNVSeparatorSide;
    FMaxSize: Integer;

    function GetName(Index: Integer): String;
    procedure SetName(Index: Integer; const Value: String);
    function GetValue(Index: Integer): String;
    procedure SetValue(Index: Integer; const Value: String);
    function GetNVSeparatorPos(Index: Integer): Integer;
  protected
    procedure SetMaxSize(Value: Integer); // virtual;
  public
    constructor Create;
    procedure FreeAndFreeObjects; // destructor inside

    function Add(const S: String): Integer; override;
    procedure DeleteFirstItem;
    procedure DeleteAndFreeObject(Index: Integer);
    procedure ClearAndFreeObjects;

    function IndexOfName(const Name: String; IgnoreCase: Boolean= True): Integer;reintroduce;
    function IndexOfValue(const Value: String; IgnoreCase: Boolean= True): Integer;
    function IndexOfNamePart(const NamePart: String; IgnoreCase: Boolean= True): Integer; // the name contains NamePart
    function IndexOfValuePart(const ValuePart: String; IgnoreCase: Boolean= True ): Integer; // the value contains ValuePart

    procedure WriteNamesToFile(const FileName: String);
    procedure WriteValuesToFile(const FileName: String);

    function GetFIFO: String;
    function GetAndDeleteItem(Index: Integer): String;

    property NVSeparatorPos[Index: Integer]: Integer read GetNVSeparatorPos;
    property NVSeparator: String read FNVSeparator write FNVSeparator;
    property NVSeparatorMainSide: TauStringListNVSeparatorSide
      read FNVSeparatorMainSide write FNVSeparatorMainSide default nvsRight;
    property Names[Index: Integer]: String read GetName write SetName;
    property Values[Index: Integer]: String read GetValue write SetValue;

    property MaxSize: Integer read FMaxSize write SetMaxSize default MaxInt;
  end;

implementation

uses Forms, Consts, RTLConsts,
  RegStr, WinSock, WinInet, Registry, ShellAPI;

const
  BoundaryIdentifier = 'HTTP-DATA-BOUNDARY';
  B64Table = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  DefaultMIMEType = 'application/octet-stream';
  { used if we can't determinate real media type }
  REG_CONTENT_TYPE = 'Content Type'; { !! do not change and not localize !! }

  INTERNET_MAX_PATH_LENGTH = 2048;
  INTERNET_MAX_SCHEME_LENGTH = 32; { longest protocol name length }

  // function InternetCrackUrl(lpszUrl: PChar; dwUrlLength, dwFlags: DWORD;
  // var lpUrlComponents: TURLComponents): BOOL; stdcall; external 'wininet.dll' name 'InternetCrackUrlA';

  { It seems that this does not work on machines with Ethernet cable
    connection. IsOnline always returns True, even if user cut cable off }


//System.SysUtils.DirectoryExists(
function IsOnline: Boolean;
const
  RemoteAccess_Key = 'System\CurrentControlSet\Services\RemoteAccess';
  RemoteAccess_Value = 'Remote Connection';
var
  Size: Integer;
  PC: Array [0 .. 4] of Char;
  Key: hKey;

  function IsIPPresent: Boolean;
  type
    TaPInAddr = Array [0 .. 10] of PInAddr;
    PaPInAddr = ^TaPInAddr;
  var
    phe: PHostEnt;
    pptr: PaPInAddr;
    Buffer: Array [0 .. 63] of ansiChar;
    I: Integer;
    GInitData: TWSAData;
    IP: ansiString;
  begin
    WSAStartup($101, GInitData);
    Result := False;
    GetHostName(Buffer, SizeOf(Buffer));
    phe := GetHostByName(Buffer);
    if phe = nil then
      Exit;
    pptr := PaPInAddr(phe^.h_addr_list);
    I := 0;
    while pptr^[I] <> nil do
    begin
      IP := inet_ntoa(pptr^[I]^);
      Inc(I);
    end;
    WSACleanup;
    Result := (IP <> '') and (IP <> '127.0.0.1');
  end;

begin
  if RegOpenKey(HKEY_LOCAL_MACHINE, RemoteAccess_Key, Key) = ERROR_SUCCESS then
  begin
    Size := 4;
    if RegQueryValueEx(Key, RemoteAccess_Value, nil, nil, @PC, @Size) = ERROR_SUCCESS
    then
      Result := PC[0] = #1
    else
      Result := IsIPPresent;
    RegCloseKey(Key);
  end
  else
    Result := IsIPPresent;
end;

{ Calculates percents. (Result = Round(Part * 100 / Entire)) }
function PercentsOf(Entire, Part: Extended): Byte;
begin
  Result := 0;
  if Entire <> 0 then
    try
      Result := Round(Part * 100 / Entire);
    except
    end;
end;

{ others }
function GetExecutableByExtension(const Extension: String): String;
var
  I: Integer;
  ExtDescription, FileDescription, St: String;
  StrList: TStringList;
begin
  Result := '';
  if (Extension = '') or (Extension = '.') then
    Exit;

  with TRegistry.Create do
    try
      try
        { open key in HKCR where stored info about needed extension }
        RootKey := HKEY_CLASSES_ROOT;
        OpenKey(Extension, False);

        ExtDescription := ReadString(''); { reading the description key }
        if (ExtDescription = '') or not OpenKey('\' + ExtDescription, False)
        then
          Exit;
        FileDescription := ReadString('');
        { reading the file description (ie: .pas = "Delphi Unit" ) }

        { reading the info about executable }
        if OpenKey('\' + ExtDescription + '\shell\open\command', False) then
          Result := ReadString('')
        else if OpenKey('\' + ExtDescription + '\shell\', False) then
        begin { trying to find executable }
          StrList := TStringList.Create;
          try
            GetKeyNames(StrList);
            I := StrList.Count;
            if I <> 0 then
            begin
              St := '';
              for I := I - 1 downto 0 do
                if Pos('open', LowerCase(StrList[I])) <> 0 then
                  St := StrList[I];

              if St <> '' then
                if OpenKey('\' + ExtDescription + '\shell\' + St + '\command',
                  False) then
                  Result := ReadString('');

              { if executable still not found then returning *any* way of opening this extension }
              if St = '' then
                for I := 0 to StrList.Count - 1 do
                  if Result = '' then
                    if OpenKey('\' + ExtDescription + '\shell\' + StrList[I] +
                      '\command', False) then
                      Result := ReadString('');
            end;
          except
          end;
          StrList.Free;
        end;
        SplitFilenameAndParams(Result, St);
      except
      end;
    finally
      Free;
    end;
end;

procedure OpenURL(URL: String; InNewWindow: Boolean);
var
  DefaultBrowser: String;
begin
  if Pos('://', URL) = 0 then
    URL := 'http://' + URL;

  if InNewWindow then
  begin
    DefaultBrowser := GetExecutableByExtension('.html');
    if DefaultBrowser <> '' then
    begin
      ShellExecute(GetDesktopWindow, 'open', PChar(DefaultBrowser), PChar(URL),
        nil, SW_SHOWNORMAL);
      Exit;
    end;
  end;
  ShellExecute(GetDesktopWindow, 'open', PChar(URL), nil, nil, SW_SHOWNORMAL);
end;




{ returns path to System directory }
function GetSystemDir: String;
var
  PC: Array [0 .. MAX_PATH + 1] of Char;
begin
  GetSystemDirectory(PC, MAX_PATH);
  Result := IncludeTrailingBackslash(StrPas(PC));
end;

{ returns path to Windows directory }
function GetWindowsDir: String;
var
  PC: Array [0 .. MAX_PATH + 1] of Char;
begin
  GetWindowsDirectory(PC, MAX_PATH);
  Result := IncludeTrailingBackslash(PC);
end;

{ returns path to a directory by value specified in TacSystemDirectory parameter }
 function GetSysDir(Dir: TauSystemDirectory): String;
begin
  if Dir = sdNone then
    Result := ''
  else
  begin
    if (Dir >= sdDesktop) and (Dir <= sdAppData) then
    begin
      case Dir of
        sdAppData:
          Result := 'AppData';
        sdDesktop:
          Result := 'Desktop';
        sdMyDocuments:
          Result := 'Personal';
        sdMyPictures:
          Result := 'My Pictures';
      else
        Result := '';
      end;
     Result := RegReadStr(REGSTR_PATH_EXPLORER + '\Shell Folders', Result,
        HKEY_CURRENT_USER);
    end
    else
    begin
      Result := GetWindowsDir;
      if Dir <> sdWindowsDir then
        case Dir of
          sdCursorsDir:
            Result := Result + 'CURSORS';
          sdHelpDir:
            Result := Result + 'HELP';
          sdMediaDir:
            Result := Result + 'MEDIA';
          sdProgramFiles:
            Result := Copy(Result, 1, 3) + 'Program Files';
          sdSystemDir:
            Result := GetSystemDir;
          sdTempDir:
            Result :=Tpath.GetTempPath;// GetTempDir;
        else
          Result := EXEDir; // current directory
        end;
    end;
    Result := IncludeTrailingBackslash(Result);
  end;
end;



{ Expands a path which contains keywords like
  %programfiles%, %windows%, %system%, %temp%, %desktop%, %mydocuments%, %mypictures%, %samples%,
  %help%, %media%, %cursors%, %appdata%
  to real path. For example, line
  %programfiles%\My Application\MyExe.exe could be converted to
  C:\Program Files\My Application\MyExe.exe, or
  %SYSTEMDIR%\mydll.dll could be converted to
  C:\WinNT\system32\mydll.dll }
function ExpandToRealPath(const Path: String; AddCurrentPathAsRoot: Boolean= True): String;
const
  TOKEN_DESKTOP = '%desktop%';
  TOKEN_MYDOCUMENTS = '%mydocuments%';
  TOKEN_MYPICTURES = '%mypictures%';
  TOKEN_APPDATA = '%appdata%';
  TOKEN_PROGRAMFILES = '%programfiles%';
  TOKEN_WINDOWS = '%windows%';
  TOKEN_SYSTEM = '%system%';
  TOKEN_TEMP = '%temp%';
  TOKEN_HELP = '%help%';
  TOKEN_MEDIA = '%media%';
  TOKEN_CURSORS = '%cursors%';
  TOKEN_CURRENT = '%current%';

  Tokens: Array [TauSystemDirectory] of String = (TOKEN_CURRENT, TOKEN_DESKTOP,
    TOKEN_MYDOCUMENTS, TOKEN_MYPICTURES, TOKEN_APPDATA, TOKEN_PROGRAMFILES,
    TOKEN_WINDOWS, TOKEN_SYSTEM, TOKEN_TEMP, TOKEN_HELP, TOKEN_MEDIA,
    TOKEN_CURSORS, '');
var
  I: TauSystemDirectory;
begin
  Result := Path;
  for I := Low(TauSystemDirectory) to TauSystemDirectory
    (Integer(High(TauSystemDirectory)) - 1) do
    if Pos(Tokens[I], LowerCase(Result)) <> 0 then
      Result := StringReplace(Result, Tokens[I], GetSysDir(I),
        [rfReplaceAll, rfIgnoreCase]);

  if AddCurrentPathAsRoot and (Length(Result) >= 3) and (Result[2] <> ':') then
  // if there is no "X:" prefix
    Result := GetSysDir(sdCurrentDir) + Result;
end;

{ True if OS is Windows Vista or higher }
function IsVista: Boolean;
var
  OS: TOSVersionInfo;
begin
  InitMSRecord(OS, SizeOf(OS));
  GetVersionEx(OS);
  Result := OS.dwMajorVersion >= 6;
end;

function Base64Encode(const Value: String): String;
var
  I, J, Shift: Integer;
  InBuf: Array [0 .. 2] of Byte;
  OutBuf: Array [0 .. 3] of Char;
begin
  J := (Length(Value) + 2) div 3;
  I := J shl 2;

  SetLength(Result, I + (I div 80) shl 1); // many thanks, Carl! ;)
  Shift := 0;
  for I := 1 to J do
  begin
    J := I - 1;
    if Length(Value) < I * 3 then
      Move(Value[J * 3 + 1], InBuf, Length(Value) - J * 3)
    else
      Move(Value[J * 3 + 1], InBuf, 3);
    OutBuf[0] := B64Table[((InBuf[0] and $FC) shr 2) + 1];
    OutBuf[1] := B64Table
      [(((InBuf[0] and $03) shl 4) or ((InBuf[1] and $F0) shr 4)) + 1];
    OutBuf[2] := B64Table
      [(((InBuf[1] and $0F) shl 2) or ((InBuf[2] and $C0) shr 6)) + 1];
    OutBuf[3] := B64Table[(InBuf[2] and $3F) + 1];
    J := J shl 2 + 1 + Shift;
    Move(OutBuf, Result[J], 4);
    if I mod 20 = 0 then
    begin
      Move(CRLF, Result[J + 4], 2);
      Inc(Shift, 2);
    end;
  end;

  if Length(Value) mod 3 = 1 then
  begin
    Result[Length(Result) - 1] := '=';
    Result[Length(Result)] := '=';
  end
  else if Length(Value) mod 3 = 2 then
    Result[Length(Result)] := '=';
end;

function GenerateAttachBoundary(Salt: Char): String;
begin
  Result := '---' + BoundaryIdentifier + '-' + Salt + '-' +
    Base64Encode(DateTimeToStr(Now)) + '---';
end;

function GetMIMEType(EXT: String): String;
var
  BufferSize: Integer;
  Buffer: Array [0 .. MAX_PATH - 1] of Char;
  Key: hKey;
begin
  Result := DefaultMIMEType; { used if we can't determinate real media type }

  if EXT = '' then
    Exit;
  EXT := LowerCase(EXT);
  if EXT[1] <> '.' then
    Insert('.', EXT, 1);

  // try to retrieve it from registry
  if RegOpenKey(HKEY_CLASSES_ROOT, PChar(EXT), Key) = ERROR_SUCCESS then
  begin
    BufferSize := MAX_PATH;
    if RegQueryValueEx(Key, REG_CONTENT_TYPE, nil, nil, @Buffer, @BufferSize) = ERROR_SUCCESS
    then
      Result := Buffer
      (* // uncomment it if you think that it's good.
        else
        begin
        Delete(EXT, 1, 1);
        // if still not found then try to substitute some common MIME-types
        // only "images", "audio", "video" and "text"
        if (EXT = 'jpg') or (EXT = 'jpeg') or (EXT = 'jpe') then
        Result := 'image/jpeg' else
        if (EXT = 'gif') then
        Result := 'image/gif' else
        if (EXT = 'bmp') then
        Result := 'image/bmp' else
        if (EXT = 'png') then
        Result := 'image/png' else
        if (EXT = 'ief') then
        Result := 'image/ief' else
        if (EXT = 'tif') or (EXT = 'tiff') then
        Result := 'image/tiff' else
        if (EXT = 'wbmp') then
        Result := 'image/vnd.wap.wbmp' else
        if (EXT = 'au') or (EXT = 'snd') then
        Result := 'audio/basic' else
        if (EXT = 'mid') or (EXT = 'midi') or (EXT = 'kar') then
        Result := 'audio/midi' else
        if (EXT = 'mpga') or (EXT = 'mp2') or (EXT = 'mp3') then
        Result := 'audio/mp3' else
        if (EXT = 'aif') or (EXT = 'aiff') or (EXT = 'aifc') then
        Result := 'audio/x-aiff' else
        if (EXT = 'ram') or (EXT = 'rm') then
        Result := 'audio/x-pm-realaudio' else
        if (EXT = 'rpm') then
        Result := 'audio/x-pm-realaudio-plugin' else
        if (EXT = 'ra') then
        Result := 'audio/x-realaudio' else
        if (EXT = 'wav') then
        Result := 'audio/wav' else
        if (EXT = 'mpeg') or (EXT = 'mpg') or (EXT = 'mpe') then
        Result := 'video/mpeg' else
        if (EXT = 'qt') or (EXT = 'mov') then
        Result := 'video/quicktime' else
        if (EXT = 'avi') then
        Result := 'video/x-msvideo' else
        if (EXT = 'movie') then
        Result := 'x-sgi-movie' else
        if (EXT = 'css') then
        Result := 'text/css' else
        if (EXT = 'html') or (EXT = 'htm') then
        Result := 'text/html' else
        if (EXT = 'asc') or (EXT = 'txt') then
        Result := 'text/plain' else
        if (EXT = 'rtx') then
        Result := 'text/rtx' else
        if (EXT = 'rtf') then
        Result := 'text/rtf' else
        if (EXT = 'sgml') or (EXT = 'sgm') then
        Result := 'text/sgml' else
        if (EXT = 'tsv') then
        Result := 'text/tab-separated-values' else
        if (EXT = 'xml') then
        Result := 'text/xml' else
        if (EXT = 'zip') then
        Result := 'application/zip' else
        if (EXT = 'js') then
        Result := 'application/x-javascript';
        end;
      *)
  end;
end;

{ SIMPLE REGISTRY UTILITIES }
function RegOpen(var Key: hKey; const KeyName: String; CanCreate: Boolean;
  Access: REGSAM): Boolean;
var
  Disposition: Integer;
begin
  if CanCreate then
    Result := RegCreateKeyEx(Key, PChar(ExcludeLeadingBackslash(KeyName)), 0,
      nil, REG_OPTION_NON_VOLATILE, KEY_ALL_ACCESS, nil, Key, @Disposition)
      = ERROR_SUCCESS
  else // for read-only access
    Result := RegOpenKeyEx(Key, PChar(ExcludeLeadingBackslash(KeyName)), 0,
      Access, Key) = ERROR_SUCCESS;
end;

function RegQuery(Key: hKey; const ValueName: String; DataType: Integer;
  Data: PByte; DataSize: Integer): Boolean;
begin
  Result := RegQueryValueEx(Key, PChar(ValueName), nil, @DataType, Data,
    @DataSize) = ERROR_SUCCESS;
  if DataType = REG_SZ then
    Result := DataSize <> 0; // no empty strings!
end;


{ Retreives string from Registry. Returns True if the "KeyName" exists or False otherwise }
function RegGetStr(const KeyName, ValueName: String; var Str: String;
  RootKey: hKey= HKEY_CURRENT_USER): Boolean;
const
  MAX_BUF_SIZE = $400;
var
  PC: PChar;
begin
  Str := '';
  Result := RegOpen(RootKey, KeyName, False, KEY_READ);
  if Result then
  begin
    GetMem(PC, MAX_BUF_SIZE);
    if RegQuery(RootKey, ValueName, REG_SZ, Pointer(PC), MAX_BUF_SIZE) then
      Str := StrPas(PC);
    FreeMem(PC);
    RegCloseKey(RootKey);
  end;
end;

{ Read string from Registry. Returns empty string if failed }
function RegReadStr(const KeyName, ValueName: String; RootKey: hKey= HKEY_CURRENT_USER): String;
begin
  RegGetStr(KeyName, ValueName, Result, RootKey);
end;




procedure SplitStr(SubStr, Str: String; var FirstPart, SecondPart: String;
  MainSide: TauSplitStrSide; LeaveSeparatorOn: TauSplitStrSides);
var
  I: Integer;
begin
  I := Pos(SubStr, Str);
  if I <> 0 then
  begin
    FirstPart := Str;
    SetLength(FirstPart, I - 1);
    Inc(I, Length(SubStr));
    SecondPart := Copy(Str, I, Length(Str) - I + Length(SubStr) + 1);

    if LEFT in LeaveSeparatorOn then
      FirstPart := FirstPart + SubStr;

    if RIGHT in LeaveSeparatorOn then
      SecondPart := SubStr + SecondPart;
  end
  else { if SubStr not found }
    if MainSide = LEFT then
    begin
      FirstPart := Str;
      SecondPart := '';
    end
    else
    begin
      FirstPart := '';
      SecondPart := Str;
    end;
end;

function LeftPart(const SubStr, Str: String): String;
var
  I: Integer;
begin
   I := Pos(SubStr, Str);
  if I <> 0 then
    Result := Copy(Str, 1, Pred(I))
  else
    Result := '';
end;

function RightPart(const SubStr, Str: String): String;
var
  I: Integer;
begin
  I := Pos(SubStr, Str);
  if I <> 0 then
    Result := Copy(Str, I + Length(SubStr), Length(Str))
  else
    Result := '';
end;

function LeftPartR(const SubStr, Str: String): String;
var
  I: Integer;
begin
  I := PosR(SubStr, Str);
  if I <> 0 then
    Result := Copy(Str, 1, Pred(I))
  else
    Result := '';
end;

function RightPartR(const SubStr, Str: String): String;
var
  I: Integer;
begin
  I := PosR(SubStr, Str);
  if I <> 0 then
    Result := Copy(Str, I + Length(SubStr), Length(Str))
  else
    Result := '';
end;

function MiddlePart(const SubStr1, SubStr2, Str: String): String;
begin
  Result := RightPart(SubStr1, Str);
  if Pos(SubStr2, Result) <> 0 then
    Result := LeftPart(SubStr2, Result);
end;

function PosR(const SubStr, Str: string): Integer;
begin
  Result := PosEx(SubStr, Str);
end;


function PosRM(const Chars: SetOfChar; const Str: String): Integer;
begin
  Result := Length(Str);
  while (Result > 0) and not(charinset(Str[Result], Chars)) do
    Dec(Result);

end;

function PosCase(const SubStr, Str: String; IgnoreCase: Boolean= True): Integer;
begin
  if IgnoreCase then
    Result := Pos(AnsiLowerCase(SubStr), AnsiLowerCase(Str))
  else
    Result := Pos(SubStr, Str);
end;


function IncludeLeadingBackslash(const St: String): String;
begin
  Result := IncludeLeadingChar(St, '\');
end;

function ExcludeLeadingBackslash(const St: String): String;
begin
  Result := ExcludeLeadingChar(St, '\');
end;

function IncludeLeadingChar(const St: String; Ch: Char= '\'): String;
begin
  if (St = '') or (St[1] <> Ch) then
    Result := Ch + St
  else
    Result := St;
end;

function ExcludeLeadingChar(const St: String; Ch: Char= '\'): String;
begin
  Result := St;
  while (Result <> '') and (Result[1] = Ch) do
    Delete(Result, 1, 1);
end;

{ splits filename and params }
procedure SplitFilenameAndParams(var FileName, Params: String);
var
  OriginalFileName, tmpFileName, tmpParams, StName: String;
  PosStart, PosEnd: Integer;

  procedure CheckExtension;
  begin
    if (ExtractFileExt(FileName) <> '') and (ExtractFileExt(tmpFileName) = '')
    then
    begin
      tmpFileName := FileName;
      tmpParams := Params;
    end
    else
    begin
      FileName := tmpFileName;
      Params := tmpParams;
    end;
  end;

begin
  FileName := Trim(FileName);
  if FileName = '' then
    Exit;

  PosStart := Pos('"', FileName);
  if PosStart <> 0 then
    Delete(FileName, PosStart, 1);
  PosEnd := Pos('"', FileName);
  if (PosStart <> 0) and (PosEnd <> 0) then
  begin
    Delete(FileName, PosEnd, 1);

    if PosStart = 1 then
    begin
      Params := Copy(FileName, PosEnd + 1, Length(FileName) - PosEnd);
      Delete(FileName, PosEnd, Length(FileName) - PosEnd + 1);

      { delete all the left quotes }
      Params := Trim(Params);
      PosStart := Pos('"', Params);
      if PosStart <> 0 then
      begin
        Delete(Params, PosStart, 1);
        PosEnd := Pos('"', Params);
        if PosEnd <> 0 then
          Delete(Params, PosEnd, 1);
      end;
    end
    else
    begin
      Params := Copy(FileName, PosStart, Length(FileName) - PosStart + 1);
      Delete(FileName, PosStart - 1, Length(FileName) - PosStart + 2);
    end;
  end
  else { if no quotes ('"') in the string then
    splitting the string by space character }
  begin
    Params := '';
    tmpParams := '';
    OriginalFileName := FileName;

    SplitStr(' -', FileName, tmpFileName, tmpParams, LEFT, [RIGHT]);
    CheckExtension;
    if Params = '' then
      SplitStr(' /', FileName, tmpFileName, tmpParams, LEFT, [RIGHT]);
    CheckExtension;
    if tmpParams = '' then
      SplitStr(' \', FileName, tmpFileName, tmpParams, LEFT, [RIGHT]);
    CheckExtension;
    if tmpParams = '' then
      SplitStr(',', FileName, tmpFileName, tmpParams, LEFT, []);
    CheckExtension;
    if tmpParams = '' then
      SplitStr(' %', FileName, tmpFileName, tmpParams, LEFT, [RIGHT]);
    CheckExtension;

    if (UpperCase(ExtractFileExt(FileName)) = '.DLL') and
      (Pos('RUNDLL', UpperCase(FileName)) <> 0) then
    begin
      SplitStr(' ', ExtractFileName(OriginalFileName), StName, Params,
        LEFT, []);
      FileName := ExtractFilePath(OriginalFileName) + StName;
    end
  end;

  FileName := Trim(FileName);
  Params := Trim(Params);
end;

function ParseURL(URL: String; var Protocol, HostName, URLPath, Username,
  Password, ExtraInfo: String; var Port: Word): Boolean;
var
  URLComp: TURLComponents;
begin
  if Pos('://', URL) = 0 then // this should be HTTP by default
    URL := 'http://' + URL;

  InitMSRecord(URLComp, SizeOf(URLComp));
  with URLComp do
  begin
    dwSchemeLength := INTERNET_MAX_SCHEME_LENGTH + 1;
    dwHostNameLength := INTERNET_MAX_HOST_NAME_LENGTH + 1;
    dwUserNameLength := INTERNET_MAX_USER_NAME_LENGTH + 1;
    dwPassWordLength := INTERNET_MAX_PASSWORD_LENGTH + 1;
    dwUrlPathLength := INTERNET_MAX_PATH_LENGTH + 1;
    dwExtraInfoLength := INTERNET_MAX_PATH_LENGTH + 1;
    GetMem(lpszScheme, INTERNET_MAX_SCHEME_LENGTH + 1);
    GetMem(lpszHostName, INTERNET_MAX_HOST_NAME_LENGTH + 1);
    GetMem(lpszUserName, INTERNET_MAX_USER_NAME_LENGTH + 1);
    GetMem(lpszPassword, INTERNET_MAX_PASSWORD_LENGTH + 1);
    GetMem(lpszUrlPath, INTERNET_MAX_PATH_LENGTH + 1);
    GetMem(lpszExtraInfo, INTERNET_MAX_PATH_LENGTH + 1);

    Result := InternetCrackUrl(PChar(URL), Length(URL), ICU_ESCAPE, URLComp);
    if Result then
    begin
      Protocol := lpszScheme;
      HostName := lpszHostName;
      URLPath := lpszUrlPath;
      Username := lpszUserName;
      Password := lpszPassword;
      ExtraInfo := lpszExtraInfo;
      Port := nPort;
    end;

    FreeMem(lpszScheme);
    FreeMem(lpszHostName);
    FreeMem(lpszUserName);
    FreeMem(lpszPassword);
    FreeMem(lpszUrlPath);
    FreeMem(lpszExtraInfo);
  end;
end;

function URLToHostName(const URL: String): String;
var
  Dummy: String;
  DummyPort: Word;
begin
  ParseURL(URL, Dummy, Result, Dummy, Dummy, Dummy, Dummy, DummyPort);
end;

function URLToFileName(const URL: String): String;
var
  I: Word;
begin
  Result := URL;
  I := Length(Result);
  if I <> 0 then
    for I := 1 to Length(Result) do
      if Result[I] = '/' then
        Result[I] := '\';
  Result := ExtractFileName(Result);
end;

{ Compares text, including case sensitivity checking }
function CaseAnsiCompareText(const S1, S2: String; CaseSensitive: Boolean= True): Integer;
begin
  if CaseSensitive then
    Result := AnsiCompareStr(S1, S2)
  else
    Result := AnsiCompareText(S1, S2);
end;

{ Compares two strings which contains version number.
  (i.e: compare "2.0.4.0" and "13.46.21.45").
  Returns:
  <0 if NewVersion < OldVersion
  =0 if NewVersion = OldVersion
  >0 if NewVersion > OldVersion
  Modifications: If some section of version number contains
  characters (i.e: "1.02b"), the section will be compared as
  usual string with StrComp(). }
function VersionCheck(const NewVersion, OldVersion: String): ShortInt;
const
  MAX_SECTIONS = 4;
type
  TVersionArrayStr = Array [1 .. MAX_SECTIONS] of String;
var
  I, VNew, VOld: Integer;
  OldVersionStr, NewVersionStr: TVersionArrayStr;

  procedure SplitVersionStr(Version: String;
    var VersionArrayStr: TVersionArrayStr);
  var
    I, P: Integer;
  begin
    Version := Version + '.';
    for I := 1 to MAX_SECTIONS do
    begin
      P := Pos('.', Version);
      if P = 0 then
        VersionArrayStr[I] := '0'
      else
        VersionArrayStr[I] := Copy(Version, 1, P - 1);
      Version := Copy(Version, P + 1, Length(Version));
    end;
  end;

begin
  Result := 0;
  SplitVersionStr(NewVersion, NewVersionStr);
  SplitVersionStr(OldVersion, OldVersionStr);

  for I := 1 to MAX_SECTIONS do
  begin
    VNew := StrToIntDef(NewVersionStr[I], -1);
    VOld := StrToIntDef(OldVersionStr[I], -1);

    if (VNew = -1) or (VOld = -1) then
    begin
      Result := StrComp(PChar(NewVersion), PChar(OldVersion));
      Exit;
    end
    else if VNew <> VOld then
    begin
      if VNew > VOld then
        Result := 1 // new version greater
      else
        Result := -1; // new version lower
      Exit;
    end;
  end;
end;

// DATE/TIME routines
{ internal routine. returns shift from GMT }
function LocalTimeBias: TDateTime;
var
  TZI: TTimeZoneInformation;
begin
  if GetTimeZoneInformation(TZI) = TIME_ZONE_ID_DAYLIGHT then
    Result := TZI.DaylightBias
  else
    Result := TZI.StandardBias;
  Result := (TZI.Bias + Result) / 1440;
end;

{ converts GMT time to local time }
function GMTToLocalTime(GMTTime: TDateTime): TDateTime;
begin
  Result := GMTTime - LocalTimeBias;
end;

{ converts string representation of Internet date/time into TDateTime }
function InternetTimeToDateTime(InternetTime: String): TDateTime;
var
  I: Integer;
  Dt, Mo, Yr, Ho, Min, Sec: Word;
  sTime, IntTimeDelim: String;
  DateTimeOffset: TDateTime;

  function Fetch(var AInput: String; const ADelim: String;
    ADelete: Boolean): String;
  var
    LPos: Integer;
  begin
    LPos := Pos(ADelim, AInput);
    if LPos = 0 then
    begin
      Result := AInput;
      if ADelete then
        AInput := '';
    end
    else
    begin
      Result := Copy(AInput, 1, LPos - 1);
      if ADelete then
        AInput := Copy(AInput, LPos + Length(ADelim), MaxInt);
    end;
  end;

  function PosInStrArray(const SearchStr: String;
    Contents: Array of String): Integer;
  begin
    for Result := Low(Contents) to High(Contents) do
      if SearchStr = Contents[Result] then
        Exit;
    Result := -1;
  end;

  function StrToDay(const ADay: String): Byte;
  begin
    Result := Succ(PosInStrArray(UpperCase(ADay), ['SUN', 'MON', 'TUE', 'WED',
      'THU', 'FRI', 'SAT']));
  end;

  function StrToMonth(const AMonth: String): Byte;
  begin
    Result := Succ(PosInStrArray(UpperCase(AMonth), ['JAN', 'FEB', 'MAR', 'APR',
      'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC']));
  end;

  procedure ParseDayOfMonth;
  begin
    Dt := StrToIntDef(Fetch(InternetTime, IntTimeDelim, True), 1);
    InternetTime := TrimLeft(InternetTime);
  end;

  procedure ParseMonth;
  begin
    Mo := StrToMonth(Fetch(InternetTime, IntTimeDelim, True));
    InternetTime := TrimLeft(InternetTime);
  end;

  function GmtOffsetStrToDateTime(S: String): TDateTime;
  begin
    Result := 0.0;
    S := Copy(Trim(S), 1, 5);
    if Length(S) > 0 then
      if charinset(S[1], ['-', '+']) then
        try
          Result := EncodeTime(StrToInt(Copy(S, 2, 2)),
            StrToInt(Copy(S, 4, 2)), 0, 0);
          if S[1] = '-' then
            Result := -Result;
        except
          Result := 0.0;
        end;
  end;

begin
  InternetTime := Trim(InternetTime);
  if Length(InternetTime) = 0 then
  begin
    Result := 0;
    Exit;
  end;

  try
    if StrToDay(Copy(InternetTime, 1, 3)) > 0 then
    begin
      Fetch(InternetTime, ' ', True);
      InternetTime := TrimLeft(InternetTime);
    end;

    // Workaround for some buggy web servers which use '-' to separate the date parts.
    if (Pos('-', InternetTime) > 1) and
      (Pos('-', InternetTime) < Pos(' ', InternetTime)) then
      IntTimeDelim := '-'
    else
      IntTimeDelim := ' ';

    // workaround for improper dates such as 'Fri, Sep 7 2001'
    // RFC 2822 states that they should be like 'Fri, 7 Sep 2001'
    if (StrToMonth(Fetch(InternetTime, IntTimeDelim, False)) > 0) then
    begin
      ParseMonth;
      ParseDayOfMonth;
    end
    else
    begin
      ParseDayOfMonth;
      ParseMonth;
    end;

    // There is sometrage date/time formats like [DayOfWeek Month DayOfMonth Time Year]
    sTime := Fetch(InternetTime, ' ', True);
    Yr := StrToIntDef(sTime, 1900);
    // Is sTime valid Integer
    if Yr = 1900 then
    begin
      Yr := StrToIntDef(InternetTime, 1900);
      InternetTime := sTime;
    end;
    if Yr < 80 then
      Inc(Yr, 2000)
    else if Yr < 100 then
      Inc(Yr, 1900);

    Result := EncodeDate(Yr, Mo, Dt);
    I := Pos(':', InternetTime);
    if I > 0 then
    begin
      // Copy time string up until next space (before GMT offset)
      sTime := Fetch(InternetTime, ' ', True);
      Ho := StrToIntDef(Fetch(sTime, ':', True), 0); // Hour
      Min := StrToIntDef(Fetch(sTime, ':', True), 0); // Min
      Sec := StrToIntDef(Fetch(sTime, ' ', True), 0); // Sec
      Result := Result + EncodeTime(Ho, Min, Sec, 0); // Complete date and time
    end;

    // GMT offset
    InternetTime := TrimLeft(InternetTime);
  except
    Result := 0.0;
  end;

  // Convert server time to local time
  if Length(InternetTime) < 5 then
    DateTimeOffset := 0.0
  else
    DateTimeOffset := GmtOffsetStrToDateTime(InternetTime);

  if DateTimeOffset < 0.0 then
    Result := Result + Abs(DateTimeOffset)
  else
    Result := Result - DateTimeOffset;

  Result := GMTToLocalTime(Result);
end;

{ converts the date/time to FileTime record }
{function DateTimeToFileTime(Time: TDateTime): TFileTime;
var
  DOSFileTime: Integer;
begin
  try
    DOSFileTime := DateTimeToFileDate(Time);
    DOSDateTimeToFileTime(LongRec(DOSFileTime).Hi,
      LongRec(DOSFileTime).Lo, Result);
  except
  end;
end;    }

{ converts the FileTime to Delphi-friendly TDateTime variable }
{function FileTimeToDateTime(Time: TFileTime): TDateTime;
var
  LocalFileTime: TFileTime;
  DOSFileTime: Integer;
begin
  try
    FileTimeToLocalFileTime(Time, LocalFileTime);
    if FileTimeToDosDateTime(LocalFileTime, LongRec(DOSFileTime).Hi,
      LongRec(DOSFileTime).Lo) then
      if DOSFileTime <> 0 then
      begin
        Result := FileDateToDateTime(DOSFileTime);
        Exit;
      end;
    Result := -1;
  except
    Result := -1;
  end;
end;      }

{ Specifies the date/time for the file }
function SetFileTimes(const FileName: String; const Created: TDateTime  = -1;
         Modified: TDateTime = -1; Accessed: TDateTime= -1): Boolean;
var
  FileHandle: hFile;
  FTCreation, FTAccess, FTWrite: TFileTime;

  function DateTimeToWinFileTime(const Value: TDateTime): TFileTime;
  var
    SystemTime: TSystemTime;
    LocalFileTime: TFileTime;
  begin
    DateTimeToSystemTime(Value, SystemTime);
    SystemTimeToFileTime(SystemTime, LocalFileTime);
    LocalFileTimeToFileTime(LocalFileTime, Result);
  end;
begin
  Result := False;
 FileHandle := CreateFile(PChar(FileName), GENERIC_WRITE, FILE_SHARE_READ or
    FILE_SHARE_WRITE, nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if FileHandle <> INVALID_HANDLE_VALUE then
  begin
    GetFileTime(FileHandle, @FTCreation, @FTAccess, @FTWrite);

    if Created <> -1 then
      FTCreation := DateTimeToWinFileTime(Created);
    if Accessed <> -1 then
      FTAccess := DateTimeToWinFileTime(Accessed);
    if Modified <> -1 then
      FTWrite := DateTimeToWinFileTime(Modified);

    Result := SetFileTime(FileHandle, @FTCreation, @FTAccess, @FTWrite);

    CloseHandle(FileHandle);
  end;
end;

{ converts the two 32bit Integer to unisgned Extended (float) type }
{function Int2x32ToInt64(const IntHi, IntLo: DWord): LongLong;



begin

  Result := IntHi;
  Result := Result shl 32 + IntLo;

end;    }



{ Returns the file size by file name }
{function ExtractFileSize(const FileName: String): LongLong;
var
  FileHandle: THandle;
  FileSizeHigh, FileSizeLow: DWord;
begin

  Result := -1;
  FileHandle := CreateFile(PChar(FileName), 0, FILE_SHARE_READ or
    FILE_SHARE_WRITE, nil, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
  if FileHandle <> INVALID_HANDLE_VALUE then
  begin
    FileSizeLow := GetFileSize(FileHandle, @FileSizeHigh);
    Result := Int2x32ToInt64(FileSizeHigh, FileSizeLow);
    CloseHandle(FileHandle);
  end;
end;}



function  ExtractFileSize(const FileName: string): Int64;
var
  fad: TWin32FileAttributeData;
begin
  if not GetFileAttributesEx(PChar(FileName), GetFileExInfoStandard, @fad) then
    RaiseLastOSError;
  Int64Rec(Result).Lo := fad.nFileSizeLow;
  Int64Rec(Result).Hi := fad.nFileSizeHigh;
end;

{ Loads the resource to stream }
function LoadResourceToStream(Instance: hInst; ResName, ResType: PChar;
  Stream: TStream): Boolean;
var
  ResSrc: hRSrc;
  ResGlobal: hGlobal;
  ResAddr: Pointer;
  ResLength: DWord;
begin
  Result := False;
  if Stream = nil then
    Exit;

  ResSrc := FindResource(Instance, ResName, ResType);
  if ResSrc = 0 then
    Exit;
  ResGlobal := LoadResource(Instance, ResSrc);
  if ResGlobal = 0 then
    Exit;
  ResAddr := LockResource(ResGlobal);
  FreeResource(ResGlobal);
  if ResAddr = nil then
    Exit;

  ResLength := SizeOfResource(Instance, ResSrc);
  if ResLength = 0 then
    Exit;

  try
    Stream.WriteBuffer(ResAddr^, ResLength);
    Result := True;
  except
  end;
end;

{ close the application very quickly }
procedure ShutdownApplication;
begin
  if Assigned(Application.MainForm) then
    Application.MainForm.Close;
  Application.Terminate;
end;

{ initialize MS-style record. fill it with 0 and set struct size to first 4 bytes }
procedure InitMSRecord(var Rec; Size: Integer);
begin
  FillChar(Rec, Size, 0);
  DWord(Rec) := Size;
end;

{ wait until StopWait will be called. The process will be suspended on that point which
  calls the Wait procedure, until StopWait will be called. After call of StopWait,
  the program will continue from next line. }
procedure Wait(var WaitHandle: THandle; Timeout: DWord = 0; CheckApplicationTermination: Boolean= True);
begin
  if Timeout = 0 then
    Timeout := INFINITE;
  WaitHandle := CreateEvent(nil, True, False, nil);
  // manual reset, start non-signaled
  try
    while (not CheckApplicationTermination or not Application.Terminated) and
      (MsgWaitForMultipleObjects(1, WaitHandle, False, Timeout, QS_ALLINPUT)
      = WAIT_OBJECT_0 + 1) do
      Application.ProcessMessages;
  finally
    CloseHandle(WaitHandle);
    WaitHandle := INVALID_HANDLE_VALUE;
  end;
end;

{ stop awaiting of Wait procedure }
procedure StopWait(var WaitHandle: THandle);
begin
  if (WaitHandle <> INVALID_HANDLE_VALUE) and (WaitHandle <> 0) then
    SetEvent(WaitHandle);
end;

{ reads the string from stream. The length of output string is the size of stream minus current position of stream }
function StreamToString(Stream: TStream): String;
var
  Len: DWord;
begin
  with Stream do
  begin
    Len := Size - Position;
    SetLength(Result, Len);
    Read(Result[1], Len);
  end;
end;

{ TauStringList }
constructor TauStringList.Create;
begin
  inherited;
  FMaxSize := MaxInt;
  FNVSeparator := '=';
end;

procedure TauStringList.FreeAndFreeObjects;
begin
  ClearAndFreeObjects;
  Free; // destructor
end;

function TauStringList.Add(const S: String): Integer;
begin
  if FMaxSize <> 0 then
  begin
    if Find(S, Result) then
      case Duplicates of
        dupIgnore:
          Exit;
        dupError:Error(@SDuplicateString, 0);
      end;

    if Count >= FMaxSize then
    begin
      DeleteFirstItem;
      if Result <> 0 then
        Dec(Result);
    end;

    if not Sorted then // add it to the end of list
      Result := Count;

    Insert(Result, S);
  end;
end;

procedure TauStringList.DeleteFirstItem;
var
  OldChanging, OldChange: TNotifyEvent;
begin
  if Count <> 0 then
  begin
    OldChanging := OnChanging;
    OldChange := OnChange;
    try
      // overriding the events (don't let them fire)
      OnChanging := nil;
      OnChange := nil;
      // delete first record
      Delete(0);
    finally
      OnChanging := OldChanging;
      OnChange := OldChange;
    end;
  end;
end;

procedure TauStringList.DeleteAndFreeObject(Index: Integer);
begin
  if Objects[Index] <> nil then
    Objects[Index].Free;
  Delete(Index);
end;

procedure TauStringList.ClearAndFreeObjects;
var
  I: Integer;
begin
  for I := Pred(Count) downto 0 do
    if Objects[I] <> nil then
      Objects[I].Free;
  Clear;
end;

function TauStringList.IndexOfName(const Name: String; IgnoreCase: Boolean= True): Integer;
begin
  for Result := 0 to Pred(GetCount) do
    if CaseAnsiCompareText(Names[Result], Name, not IgnoreCase) = 0 then
      Exit;
  Result := -1;
end;

function TauStringList.IndexOfValue(const Value: String; IgnoreCase: Boolean = True): Integer;
begin
  for Result := 0 to Pred(GetCount) do
    if CaseAnsiCompareText(Values[Result], Value, not IgnoreCase) = 0 then
      Exit;
  Result := -1;
end;

function TauStringList.IndexOfNamePart(const NamePart: String;IgnoreCase: Boolean= True): Integer;
// the name contains NamePart
begin
  for Result := 0 to Pred(GetCount) do
    if IgnoreCase then
      if Pos(NamePart, Names[Result]) <> 0 then
        Exit
      else
    else if Pos(LowerCase(NamePart), LowerCase(Names[Result])) <> 0 then
      Exit;
  Result := -1;
end;

function TauStringList.IndexOfValuePart(const ValuePart: String;IgnoreCase: Boolean= True): Integer;
// the value contains ValuePart
begin
  for Result := 0 to Pred(GetCount) do
    if IgnoreCase then
      if Pos(ValuePart, Values[Result]) <> 0 then
        Exit
      else
    else if Pos(LowerCase(ValuePart), LowerCase(Values[Result])) <> 0 then
      Exit;
  Result := -1;
end;

procedure TauStringList.WriteNamesToFile(const FileName: String);
var
  I: Integer;
  Dummy: DWord;
  FileHandle: hFile;
begin
  FileHandle := INVALID_HANDLE_VALUE;
  I := 0;
  try
    while I < Count do
    begin
      if Names[I] <> '' then
      begin
        if FileHandle = INVALID_HANDLE_VALUE then
          FileHandle := CreateFile(PChar(FileName), GENERIC_WRITE,
            FILE_SHARE_READ or FILE_SHARE_WRITE, nil, CREATE_ALWAYS,
            FILE_ATTRIBUTE_NORMAL, 0);
        WriteFile(FileHandle, PChar(Names[I] + #13#10)^, Length(Names[I]) + 2,
          Dummy, nil);
      end;
      Inc(I);
    end;
  finally
    if FileHandle <> INVALID_HANDLE_VALUE then
      CloseHandle(FileHandle);
  end;
end;

procedure TauStringList.WriteValuesToFile(const FileName: String);
var
  I: Integer;
  Dummy: DWord;
  FileHandle:THandle;
begin
  FileHandle := INVALID_HANDLE_VALUE;
  I := 0;
  try
    while I < Count do
    begin
      if Values[I] <> '' then
      begin
        if FileHandle = INVALID_HANDLE_VALUE then
          FileHandle := CreateFile(PChar(FileName), GENERIC_WRITE,
            FILE_SHARE_READ or FILE_SHARE_WRITE, nil, CREATE_ALWAYS,
            FILE_ATTRIBUTE_NORMAL, 0);
        WriteFile(FileHandle, PChar(Values[I] + #13#10)^, Length(Values[I]) + 2,
          Dummy, nil);
      end;
      Inc(I);
    end;
  finally
    if FileHandle <> INVALID_HANDLE_VALUE then
      CloseHandle(FileHandle);
  end;
end;

function TauStringList.GetNVSeparatorPos(Index: Integer): Integer;
begin
  if FNVSeparatorMainSide = nvsLeft then
    Result := Pos(FNVSeparator, Strings[Index])
  else
    Result := PosR(FNVSeparator, Strings[Index]);
end;

function TauStringList.GetName(Index: Integer): String;
var
  P: Integer;
begin
  P := NVSeparatorPos[Index];
  if P <> 0 then
    Result := Copy(Strings[Index], 1, Pred(P))
  else
    Result := Strings[Index];
end;

procedure TauStringList.SetName(Index: Integer; const Value: String);
var
  P: Integer;
begin
  P := NVSeparatorPos[Index];
  if P <> 0 then
    Strings[Index] := Value + FNVSeparator + Values[Index];
end;

function TauStringList.GetValue(Index: Integer): String;
var
  P: Integer;
begin
  P := NVSeparatorPos[Index];
  if P <> 0 then
    Result := Copy(Strings[Index], P + Length(FNVSeparator), MaxInt)
  else
    Result := '';
end;

procedure TauStringList.SetValue(Index: Integer; const Value: String);
var
  P: Integer;
begin
  P := NVSeparatorPos[Index];
  if P <> 0 then
    Strings[Index] := Names[Index] + FNVSeparator + Value
  else
    Strings[Index] := Names[Index] + FNVSeparator + Value;
end;

procedure TauStringList.SetMaxSize(Value: Integer);
begin
  if FMaxSize <> Value then
  begin
    while (Count > 0) and (FMaxSize < Value) do
      DeleteFirstItem;

    FMaxSize := Value;
  end;
end;

function TauStringList.GetFIFO: String;
begin
  if Count <> 0 then
  begin
    Result := Strings[0];
    DeleteFirstItem;
  end
  else
    Result := '';
end;

function TauStringList.GetAndDeleteItem(Index: Integer): String;
begin
  Result := Strings[Index];
  Delete(Index);
end;

initialization

EXEName := Application.EXEName;
EXEDir := ExtractFilePath(EXEName);
if IsVista and (Pos(LowerCase(EXEDir), '\appdata\local\virtualstore') <> 0) then
begin
  EXEDir := IncludeTrailingBackslash(GetCurrentDir);
  EXEName := EXEDir + ExtractFileName(EXEName);
{$IFDEF D3}
  Assert(not FileExists(EXEName), 'CurrentFolder has been changed!?!');
{$ENDIF}
end;

end.
