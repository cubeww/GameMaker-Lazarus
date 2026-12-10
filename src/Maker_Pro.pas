unit Maker_Pro;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls;

type
  TRegistrationForm = class(TForm)
    InfoPanel: TPanel;
    HeadText: TPanel;
    Panel1: TPanel;
    CloseBtn: TButton;
    WebsiteBtn: TButton;
    ActivationBtn: TButton;
    Panel2: TPanel;
    Label1: TLabel;
    FeatureLabel: TLabel;
    Label4: TLabel;
    FeatureTimer: TTimer;
    Label2: TLabel;
    PurchaseBtn: TButton;
    Label3: TLabel;
    Label5: TLabel;
    procedure WebsiteBtnClick(Sender: TObject);
    procedure ActivationBtnClick(Sender: TObject);
    procedure FormCanResize(Sender: TObject; var NewWidth, NewHeight: Integer;
      var Resize: Boolean);
    procedure FeatureTimerTimer(Sender: TObject);
    procedure PurchaseBtnClick(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  RegistrationForm: TRegistrationForm;

function Pro_Check: Boolean;
function Pro_Check_Force: Boolean;
procedure Pro_Show;

implementation

uses
  Support_File, Maker_SoftWrap, Library_Main, Object_Main, TimeLine_Main;

{$R *.lfm}

var
  proedition: Boolean = False;
  prochecked: Boolean = False;

function CreateFeatureText: string;
var
  r: Integer;
begin
  r := Random(20) + 1;
  Result := 'Reason ' + IntToStr(r) + ':' + #13 + #10 + '    ';
  case r of
    1:  Result := Result + 'You will no longer be reminded of upgrading to the Pro Edition when you start the program.';
    2:  Result := Result + 'There are actions and functions to color blend, rotate, or scale the sprites in the game. You can also make them partially translucent.';
    3:  Result := Result + 'There are additional actions to play music from CDs.';
    4:  Result := Result + 'There are additional actions and functions to draw for example rotated and colorized text, colorized shapes, and textured polygons.';
    5:  Result := Result + 'You can use sound effects like echo and chorus and you can use positional sound such that sound comes from a particular direction.';
    6:  Result := Result + 'You can show movies in your games and you can create splash screens with images and texts.';
    7:  Result := Result + 'There is a particle system to create explosions, fireworks, flames, rain, and other effects.';
    8:  Result := Result + 'There is a large collection of function for 3D graphics such that you can create 3D games.';
    9:  Result := Result + 'It is possible to create multiplayer games that can be played over a network.';
    10: Result := Result + 'You can define your own room transitions and there is a whole set of additional transitions available.';
    11: Result := Result + 'You can use functions to create, load, and modify resources (sprites, backgrounds, etc.) while the game is running.';
    12: Result := Result + 'There is a large collection of functions to create and use data structures in which you can store data and retrieve it.';
    13: Result := Result + 'There are functions for motion planning that make it easy to let a character move to a particular location while avoiding collisions.';
    14: Result := Result + 'You get the possibility to include additional files in the game executables that can be used when the game is run.';
    15: Result := Result + 'You can use all sorts of Windows dialogs to display messages, ask queries, select colors, etc.';
    16: Result := Result + 'You will get the possibility to print texts and images from within the game.';
    17: Result := Result + 'You will get access to an increasing number of extension packages that extend the possibilities of Game Maker in many ways.';
    18: Result := Result + 'Your games will look more professional as no pop-up logo is shown when the game starts.';
    19: Result := Result + 'You will be able to create your own extensions of Game Maker using Dynamic Link Libraries.';
    20: Result := Result + 'You will be able to create your own action libraries and use libraries created by others.';
    else
      Result := Result + 'You will get access to an increasing number of extension packages that extend the possibilities of Game Maker in many ways.';
  end;
end;

function Pro_Check: Boolean;
begin
  prochecked := True;
  Result := True;
end;

function Pro_Check_Force: Boolean;
begin
  proedition := True;
  prochecked := True;
  Result := True;
end;

procedure Pro_Show;
begin
  if not Pro_Check then
  begin
    RegistrationForm.FeatureLabel.Caption := CreateFeatureText;
    RegistrationForm.ShowModal;
  end;
end;

procedure TRegistrationForm.PurchaseBtnClick(Sender: TObject);
begin
  SW_PurchaseNow(Application.MainForm.Handle);
  if SW_IsRegistered('') = 1 then
  begin
    proedition := True;
    ShowMessage('Your copy of Game Maker is now upgraded to the Pro Edition.');
    Library_Init_Standard;
    Library_Init_Extension;
    Object_Adapt_Action_Panel;
    TimeLine_Adapt_Action_Panel;
    Close;
  end;
end;

procedure TRegistrationForm.ActivationBtnClick(Sender: TObject);
begin
  SW_ActivateLicenseNow(Application.MainForm.Handle);
  if SW_IsRegistered('') = 1 then
  begin
    proedition := True;
    ShowMessage('Your copy of Game Maker is now upgraded to the Pro Edition.');
    Library_Init_Standard;
    Library_Init_Extension;
    Object_Adapt_Action_Panel;
    TimeLine_Adapt_Action_Panel;
    Close;
  end;
end;

procedure TRegistrationForm.WebsiteBtnClick(Sender: TObject);
begin
  File_ShellExecute('open', 'http://www.yoyogames.com/upgrade', '', False);
end;

procedure TRegistrationForm.CloseBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TRegistrationForm.FormCanResize(Sender: TObject; var NewWidth,
  NewHeight: Integer; var Resize: Boolean);
begin
  Resize := False;
end;

procedure TRegistrationForm.FeatureTimerTimer(Sender: TObject);
begin
  FeatureLabel.Caption := CreateFeatureText;
end;

end.
