unit lcheck;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls;

type
  TLicenseCheckProc = function(ALicenseData: Pointer): Boolean of object;

  Tscan = class(TForm)
    azs: TTimer;
    procedure azs_t(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FCheckFunc: TLicenseCheckProc;
  public
    function cek(ALicenseData: Pointer): Boolean;
  end;

var
  scan: Tscan;

implementation

uses
  Maker_License, Maker_Registration;

{$R *.lfm}

procedure Tscan.FormCreate(Sender: TObject);
begin
  FCheckFunc := cek;
end;

function Tscan.cek(ALicenseData: Pointer): Boolean;
begin
  Result := License_Check;
end;

procedure Tscan.azs_t(Sender: TObject);
var
  IsProEdition: Boolean;
begin
  if Assigned(FCheckFunc) then
    FCheckFunc(nil);
  IsProEdition := Pro_Check;
  Pro_Check_Direct;
  if IsProEdition and Assigned(FCheckFunc) then
    FCheckFunc(nil);
  azs.Interval := Random(600000) + 251614;
end;

end.
