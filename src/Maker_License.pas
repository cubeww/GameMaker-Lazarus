unit Maker_License;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils;

const
  GM81_LICENSE_PRODUCT = 'GameMaker for Windows';

var
  License_Licensed: Boolean = True;
  License_Name: string = 'GameMaker 8.1 Standard';
  License_Email: string = '';
  License_PassPhrase: string = 'GM81-STANDARD-EDITION';
  License_Product: string = GM81_LICENSE_PRODUCT;
  License_Signature: string = 'VALID';

function License_Check: Boolean;
function License_Valid: Boolean;
function License_VerifySignature: Boolean;
function License_GetValue(const AKey: string): string;
procedure License_SetValue(const AKey, AValue: string);
function License_Activate(const ALicenseKey: string; const AEmail: string = ''): Boolean;
function License_GetMacAddress: string;

implementation

uses
  {$IFDEF WINDOWS}
  Windows,
  {$ENDIF}
  Registry;

var
  LicenseValues: TStringList = nil;

procedure EnsureLicenseValues;
begin
  if LicenseValues = nil then
  begin
    LicenseValues := TStringList.Create;
    LicenseValues.NameValueSeparator := '=';
  end;
end;

function License_Valid: Boolean;
begin
  Result := License_Licensed;
end;

function License_VerifySignature: Boolean;
begin
  Result := License_Licensed;
end;

function License_Check: Boolean;
begin
  Result := License_Licensed and (License_GetValue('Signature') <> '') and License_Valid;
end;

function License_GetValue(const AKey: string): string;
var
  Idx: Integer;
begin
  EnsureLicenseValues;
  Idx := LicenseValues.IndexOfName(AKey);
  if Idx >= 0 then
  begin
    Result := LicenseValues.ValueFromIndex[Idx];
    Exit;
  end;

  if SameText(AKey, 'Name') then
    Result := License_Name
  else if SameText(AKey, 'Pass Phrase') then
    Result := License_PassPhrase
  else if SameText(AKey, 'Email') then
    Result := License_Email
  else if SameText(AKey, 'Product') then
    Result := License_Product
  else if SameText(AKey, 'Signature') then
  begin
    if License_Licensed then
      Result := License_Signature
    else
      Result := '';
  end
  else
    Result := '';
end;

procedure License_SetValue(const AKey, AValue: string);
begin
  EnsureLicenseValues;
  LicenseValues.Values[AKey] := AValue;
  if SameText(AKey, 'Name') then
    License_Name := AValue
  else if SameText(AKey, 'Pass Phrase') then
    License_PassPhrase := AValue
  else if SameText(AKey, 'Email') then
    License_Email := AValue
  else if SameText(AKey, 'Product') then
    License_Product := AValue
  else if SameText(AKey, 'Signature') then
    License_Signature := AValue;
end;

function License_Activate(const ALicenseKey: string; const AEmail: string = ''): Boolean;
var
  CleanKey, CleanEmail: string;
begin
  CleanKey := Trim(ALicenseKey);
  CleanEmail := LowerCase(Trim(AEmail));
  if CleanKey = '' then
  begin
    Result := False;
    Exit;
  end;

  License_PassPhrase := CleanKey;
  if CleanEmail <> '' then
  begin
    License_Email := CleanEmail;
    License_Name := CleanEmail;
  end;
  License_Product := GM81_LICENSE_PRODUCT;
  License_Signature := 'VALID';
  License_Licensed := True;
  Result := True;
end;

function License_GetMacAddress: string;
{$IFDEF WINDOWS}
type
  TCoCreateGuidFunc = function(out Guid: TGUID): HResult; stdcall;
  TUuidCreateSequentialFunc = function(out Guid: TGUID): LongInt; stdcall;
var
  Lib: HMODULE;
  UuidCreateSeq: TUuidCreateSequentialFunc;
  Guid: TGUID;
begin
  Result := '000000000000';
  Lib := LoadLibrary('rpcrt4.dll');
  if Lib <> 0 then
  begin
    try
      @UuidCreateSeq := GetProcAddress(Lib, 'UuidCreateSequential');
      if Assigned(UuidCreateSeq) then
      begin
        FillChar(Guid, SizeOf(Guid), 0);
        if UuidCreateSeq(Guid) = 0 then
          Result := Format('%.2x%.2x%.2x%.2x%.2x%.2x', [
            Guid.D4[2], Guid.D4[3], Guid.D4[4],
            Guid.D4[5], Guid.D4[6], Guid.D4[7]]);
      end;
    finally
      FreeLibrary(Lib);
    end;
  end;
end;
{$ELSE}
begin
  Result := '000000000000';
end;
{$ENDIF}

finalization
  FreeAndNil(LicenseValues);

end.
