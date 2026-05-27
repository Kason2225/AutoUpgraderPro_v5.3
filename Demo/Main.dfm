object Form1: TForm1
  Left = 369
  Top = 218
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'AutoUpgrader Pro demo'
  ClientHeight = 310
  ClientWidth = 487
  Color = clBtnFace
  Font.Charset = ANSI_CHARSET
  Font.Color = clWindowText
  Font.Height = -15
  Font.Name = 'Segoe UI'
  Font.Style = []
  OldCreateOrder = True
  PixelsPerInch = 96
  TextHeight = 20
  object Label1: TLabel
    Left = 34
    Top = 72
    Width = 374
    Height = 20
    Caption = '"Updated version" of this demo program will taken from'
  end
  object Label3: TLabel
    Left = 34
    Top = 160
    Width = 59
    Height = 20
    Caption = 'Progress:'
  end
  object Label4: TLabel
    Left = 34
    Top = 28
    Width = 404
    Height = 20
    Caption = 'Make your software auto-upgradable with just 1 line of code:'
  end
  object Label5: TLabel
    Left = 34
    Top = 42
    Width = 228
    Height = 20
    Caption = '"auAutoUpgrader1.CheckUpdates"'
  end
  object Label6: TLabel
    Left = 34
    Top = 112
    Width = 206
    Height = 20
    Caption = 'Upgrade information stored at:'
  end
  object URLLabel1: TLabel
    Left = 34
    Top = 94
    Width = 261
    Height = 16
    Hint = '"Updated" version of *this* program'
    Caption = 'https://your-domain.com/download/MyApp.exe'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -13
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsUnderline]
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    OnClick = URLLabel1Click
  end
  object URLLabel2: TLabel
    Left = 34
    Top = 134
    Width = 377
    Height = 16
    Hint = 'Upgrade information (Info-file)'
    Caption = 'https://your-domain.com/download/AutoUpgraderPro.inf'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -13
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsUnderline]
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    OnClick = URLLabel2Click
  end
  object Button1: TButton
    Left = 39
    Top = 210
    Width = 198
    Height = 35
    Caption = 'Check program updates...'
    TabOrder = 0
    OnClick = Button1Click
  end
  object ProgressBar1: TProgressBar
    Left = 0
    Top = 283
    Width = 487
    Height = 27
    Align = alBottom
    TabOrder = 1
  end
  object Button2: TButton
    Left = 267
    Top = 210
    Width = 160
    Height = 35
    Caption = 'GetTempPath'
    TabOrder = 2
    OnClick = Button2Click
  end
  object AutoUpgraderPro1: TauAutoUpgrader
    VersionDate = '05/26/2026'
    VersionDateAutoSet = True
    VersionNumber = '1'
    ShowMessages = [mAskUpgrade, mConnLost, mHostUnreachable, mLostFile, mNoInfoFile, mNoUpdateAvailable, mPasswordRequest]
    AllowedInstallDirs.Strings = (
      'C:\Program Files (x86)\Embarcadero\Studio\20.0\bin\')
    BackupExtension = '.auBackup'
    OnProgress = AutoUpgraderPro1Progress
    OnAborted = AutoUpgraderPro1Aborted
    OnNoUpdateAvailable = AutoUpgraderPro1NoUpdateAvailable
    Left = 378
    Top = 154
  end
end
