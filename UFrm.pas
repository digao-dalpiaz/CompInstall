{------------------------------------------------------------------------------
Component Installer app
Developed by Rodrigo Depine Dalpiaz (digao dalpiaz)
Delphi utility app to auto-install component packages into IDE

https://github.com/digao-dalpiaz/CompInstall

Please, read the documentation at GitHub link.
------------------------------------------------------------------------------}

unit UFrm;

interface

uses Vcl.Forms, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls, Vcl.Buttons,
  Vcl.Controls, System.Classes,
  //
  Vcl.Graphics, System.Generics.Collections, UDefinitions;

type
  TFrm = class(TForm)
    M: TRichEdit;
    TopBox: TPanel;
    LbComponentName: TLabel;
    EdCompName: TEdit;
    LbComponentVersion: TLabel;
    EdCompVersion: TEdit;
    BoxPlatforms: TGroupBox;
    CkWin32: TCheckBox;
    CkWin64: TCheckBox;
    CkWin64M: TCheckBox;
    CkLinux: TCheckBox;
    CkAndoid32: TCheckBox;
    CkAndroid64: TCheckBox;
    CkIOS: TCheckBox;
    CkMac: TCheckBox;
    LbDelphiVersion: TLabel;
    EdDV: TComboBox;
    BtnInstall: TBitBtn;
    LbInstallLog: TLabel;
    BoxDigao: TPanel;
    LbVersion: TLabel;
    LbDigaoDalpiaz: TLinkLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure BtnInstallClick(Sender: TObject);
    procedure LbDigaoDalpiazLinkClick(Sender: TObject; const Link: string;
      LinkType: TSysLinkType);
    procedure FormShow(Sender: TObject);
  private
    D: TDefinitions;
    DefLoaded: Boolean;
    procedure ConfigurePlatformCheckBoxes;
  public
    procedure LoadDefinitions;

    procedure SetButtons(bEnabled: Boolean);
    procedure Log(const A: string; bBold: Boolean = True; Color: TColor = clBlack);
  end;

var
  Frm: TFrm;

implementation

{$R *.dfm}

uses System.SysUtils, Vcl.Dialogs, System.UITypes,
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI,
  UCommon, UProcess, UGitHub, UDelphiVersionCombo;

procedure TFrm.Log(const A: string; bBold: Boolean = True; Color: TColor = clBlack);
begin
  //log text at RichEdit control, with some formatted rules

  M.SelStart := Length(M.Text);

  if bBold then
    M.SelAttributes.Style := [fsBold]
  else
    M.SelAttributes.Style := [];

  M.SelAttributes.Color := Color;

  M.SelText := A+#13#10;

  SendMessage(M.Handle, WM_VSCROLL, SB_BOTTOM, 0); //scroll to bottom
end;

procedure TFrm.LoadDefinitions;
begin
  if Assigned(D) then D.Free;

  DefLoaded := False;

  D := TDefinitions.Create;
  try
    D.LoadIniFile(AppDir+INI_FILE_NAME);

    EdCompName.Text := D.CompName;
    EdCompVersion.Text := D.CompVersion;

    TDelphiVersionComboLoader.Load(EdDV, D.DelphiVersions);

    ConfigurePlatformCheckBoxes;

    DefLoaded := True;
  except
    on E: Exception do
      Log('Error loading component definitions: '+E.Message, True, clRed);
  end;
end;

procedure TFrm.ConfigurePlatformCheckBoxes;
var
  I: Integer;
  CheckBox: TCheckBox;
begin
  for I := 0 to BoxPlatforms.ControlCount - 1 do
    if BoxPlatforms.Controls[I] is TCheckBox then
    begin
      CheckBox := TCheckBox(BoxPlatforms.Controls[I]);
      CheckBox.Enabled := D.HasPlatform(CheckBox.Tag);
      CheckBox.Checked := CheckBox.Enabled;
    end;
end;

procedure TFrm.FormCreate(Sender: TObject);
begin
  ReportMemoryLeaksOnShutdown := True;

  AppDir := ExtractFilePath(Application.ExeName);

  LoadDefinitions;
end;

procedure TFrm.FormDestroy(Sender: TObject);
begin
  D.Free;
  TDelphiVersionComboLoader.Clear(EdDV);
end;

procedure TFrm.FormShow(Sender: TObject);
begin
  if DefLoaded then
    CheckGitHubUpdate(D.GitHubRepository, D.CompVersion);
end;

procedure TFrm.LbDigaoDalpiazLinkClick(Sender: TObject; const Link: string;
  LinkType: TSysLinkType);
begin
  ShellExecute(0, '', PChar(Link), '', '', SW_SHOWNORMAL);
end;

procedure TFrm.BtnInstallClick(Sender: TObject);
var
  P: TProcess;
  I: Integer;
  CheckBox: TCheckBox;
  Platforms: TList<Integer>;
begin
  if not DefLoaded then
    raise Exception.Create('Component definitions are not loaded');

  M.Clear; //clear log

  if EdDV.ItemIndex=-1 then
  begin
    MessageDlg('Select one Delphi version', mtError, [mbOK], 0);
    EdDV.SetFocus;
    Exit;
  end;

  //check if Delphi IDE is running
  if FindWindow('TAppBuilder', nil)<>0 then
  begin
    MessageDlg('Please, close Delphi IDE first!', mtError, [mbOK], 0);
    Exit;
  end;

  Platforms := TList<Integer>.Create;
  try
    for I := 0 to BoxPlatforms.ControlCount - 1 do
      if BoxPlatforms.Controls[I] is TCheckBox then
      begin
        CheckBox := TCheckBox(BoxPlatforms.Controls[I]);
        if CheckBox.Checked then
          Platforms.Add(CheckBox.Tag);
      end;

    if Platforms.Count = 0 then
    begin
      MessageDlg('Select at least one target platform', mtError, [mbOK], 0);
      Exit;
    end;

    SetButtons(False);
    Refresh;

    P := TProcess.Create(D,
      TDelphiVersionItem(EdDV.Items.Objects[EdDV.ItemIndex]).InternalNumber,
      Platforms.ToArray);
    P.Start;
  finally
    Platforms.Free;
  end;
end;

procedure TFrm.SetButtons(bEnabled: Boolean);
begin
  BtnInstall.Enabled := bEnabled;
end;

end.
