unit GM81_Compat;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Controls, ExtCtrls, Graphics, LCLIntf;

type
  TWebBrowser = class(TPanel)
  private
    FLocationURL: string;
    FOnNavigateComplete2: TNotifyEvent;
    FOnDocumentComplete: TNotifyEvent;
    FOnBeforeNavigate2: TNotifyEvent;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Navigate(const URL: string); overload;
    procedure Navigate(const URL: WideString; var Flags: OleVariant); overload;
    procedure GoBack;
    procedure GoForward;
    procedure Stop;
    procedure Refresh;
    property LocationURL: string read FLocationURL;
  published
    property OnNavigateComplete2: TNotifyEvent read FOnNavigateComplete2 write FOnNavigateComplete2;
    property OnDocumentComplete: TNotifyEvent read FOnDocumentComplete write FOnDocumentComplete;
    property OnBeforeNavigate2: TNotifyEvent read FOnBeforeNavigate2 write FOnBeforeNavigate2;
  end;

  TScreenTipsManager = class(TComponent)
  private
    FLeft: Integer;
    FTop: Integer;
  published
    property Left: Integer read FLeft write FLeft;
    property Top: Integer read FTop write FTop;
  end;

  TXPManifest = class(TComponent)
  private
    FLeft: Integer;
    FTop: Integer;
  published
    property Left: Integer read FLeft write FLeft;
    property Top: Integer read FTop write FTop;
  end;

implementation

constructor TWebBrowser.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BevelOuter := bvLowered;
  Color := clWhite;
  Caption := '';
end;

procedure TWebBrowser.Navigate(const URL: string);
begin
  FLocationURL := URL;
  Caption := URL;
end;

procedure TWebBrowser.Navigate(const URL: WideString; var Flags: OleVariant);
begin
  Navigate(string(URL));
end;

procedure TWebBrowser.GoBack;
begin
end;

procedure TWebBrowser.GoForward;
begin
end;

procedure TWebBrowser.Stop;
begin
end;

procedure TWebBrowser.Refresh;
begin
end;

initialization
  RegisterClasses([TWebBrowser, TScreenTipsManager, TXPManifest]);

end.
