unit UDefinitions;

interface

uses System.Generics.Collections, System.Classes;

const DEFINITIONS_VERSION = 3; //current definitions template

type
  TPlatformInfo = record
    IniName: string;
    MSBuildName: string;
  end;

const
  PLATFORM_INFO: array[0..7] of TPlatformInfo = (
    (IniName: 'win32'; MSBuildName: 'Win32'),
    (IniName: 'win64'; MSBuildName: 'Win64'),
    (IniName: 'win64modern'; MSBuildName: 'Win64x'),
    (IniName: 'linux64'; MSBuildName: 'Linux64'),
    (IniName: 'android32'; MSBuildName: 'Android'),
    (IniName: 'android64'; MSBuildName: 'Android64'),
    (IniName: 'ios64'; MSBuildName: 'iOSDevice64'),
    (IniName: 'macos64'; MSBuildName: 'OSX64')
  );

function PlatformIndexFromIniName(const AName: string): Integer;

type
  TPackage = class
  public
    Name: string;
    Path: string;
    DelphiVersions: string;
    Platforms: TList<Integer>;
    PublishFiles: TStringList;
    Install: Boolean;
    function SupportsPlatform(aPlatformIndex: Integer): Boolean;

    constructor Create;
    destructor Destroy; override;
  end;
  TPackages = class(TObjectList<TPackage>);

  TDefinitions = class
  public
    IniVersion: Integer;
    CompName: string;
    CompVersion: string;
    DelphiVersions: string;
    AddLibrary: Boolean;
    OutputPath: string;
    Packages: TPackages;

    GitHubRepository: string;

    procedure LoadIniFile(const aFile: string);

    function HasPlatform(aPlatformIndex: Integer): Boolean;

    constructor Create;
    destructor Destroy; override;
  end;

implementation

uses System.IniFiles, System.SysUtils;

function PVToEnter(const A: string): string;
begin
  //replaces all ";" to ENTER definition
  Result := StringReplace(A, ';', #13#10, [rfReplaceAll]);
end;

function PlatformIndexFromIniName(const AName: string): Integer;
var
  I: Integer;
begin
  for I := Low(PLATFORM_INFO) to High(PLATFORM_INFO) do
    if SameText(AName, PLATFORM_INFO[I].IniName) then
      Exit(I);
  raise Exception.CreateFmt('Unsupported platform "%s" in Platforms setting', [AName]);
end;

procedure TDefinitions.LoadIniFile(const aFile: string);
var
  Ini: TIniFile;
  Sec, PlatformName: string;
  PlatformIndex: Integer;
  S, PlatformItems: TStringList;
  P: TPackage;
begin
  if not FileExists(aFile) then
    raise Exception.Create('Ini file not found');

  Ini := TIniFile.Create(aFile);
  try
    IniVersion := Ini.ReadInteger('Template', 'IniVersion', 1);
    if IniVersion>DEFINITIONS_VERSION then
      raise Exception.Create('Unsupported ini version. You probably need to update Component Installer!');

    CompName := Ini.ReadString('General', 'Name', '');
    if CompName='' then
      raise Exception.Create('Component name not specifyed at ini file');

    CompVersion := Ini.ReadString('General', 'Version', '');
    if CompVersion='' then
      raise Exception.Create('Component version not specifyed at ini file');

    DelphiVersions := Ini.ReadString('General', 'DelphiVersions', ''); //splitted by ";"
    if DelphiVersions='' then
      raise Exception.Create('No Delphi version specifyed at ini file');

    AddLibrary := Ini.ReadBool('General', 'AddLibrary', False);
    OutputPath := Ini.ReadString('General', 'OutputPath', '');

    S := TStringList.Create;
    PlatformItems := TStringList.Create;
    try
      Ini.ReadSections(S);

      for Sec in S do
      begin
        if not Sec.StartsWith('P_') then Continue;

        P := TPackage.Create;
        Packages.Add(P);

        P.Name := Sec.Substring(2);
        P.Path := Ini.ReadString(Sec, 'Path', '');
        P.DelphiVersions := Ini.ReadString(Sec, 'DelphiVersions', '');
        if IniVersion < 3 then
        begin
          P.Platforms.Add(0); //win32
          if Ini.ReadBool(Sec, 'Allow64bit', False) then
            P.Platforms.Add(1); //win64
        end else
        begin
          PlatformItems.Text := PVToEnter(Ini.ReadString(Sec, 'Platforms', ''));
          for PlatformName in PlatformItems do
          begin
            PlatformIndex := PlatformIndexFromIniName(PlatformName);
            if not P.Platforms.Contains(PlatformIndex) then //avoid duplicate
              P.Platforms.Add(PlatformIndex);
          end;

          if P.Platforms.Count = 0 then
            raise Exception.CreateFmt('No valid platforms defined in section [%s]', [Sec]);
        end;
        P.PublishFiles.Text := PVToEnter( Ini.ReadString(Sec, 'PublishFiles', '') );
        P.Install := Ini.ReadBool(Sec, 'Install', False);
      end;

      if Packages.Count=0 then
        raise Exception.Create('No package found in the ini file');

    finally
      PlatformItems.Free;
      S.Free;
    end;

    GitHubRepository := Ini.ReadString('GitHub', 'Repository', '');

  finally
    Ini.Free;
  end;
end;

{ TDefinitions }

constructor TDefinitions.Create;
begin
  inherited;
  Packages := TPackages.Create;
end;

destructor TDefinitions.Destroy;
begin
  Packages.Free;
  inherited;
end;

function TDefinitions.HasPlatform(aPlatformIndex: Integer): Boolean;
var
  P: TPackage;
begin
  Result := False;

  for P in Packages do
    if P.SupportsPlatform(aPlatformIndex) then
    begin
      Result := True;
      Break;
    end;
end;

{ TPackage }

constructor TPackage.Create;
begin
  inherited;
  PublishFiles := TStringList.Create;
  Platforms := TList<Integer>.Create;
end;

destructor TPackage.Destroy;
begin
  PublishFiles.Free;
  Platforms.Free;
  inherited;
end;

function TPackage.SupportsPlatform(aPlatformIndex: Integer): Boolean;
begin
  Result := Platforms.Contains(aPlatformIndex);
end;

end.
