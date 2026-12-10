unit Maker_SoftWrap;

{$mode delphi}{$H+}

interface

function SW_IsRegistered(fn: string): Integer;
function SW_PurchaseNow(hwnd: Integer): Integer;
function SW_ActivateLicenseNow(hwnd: Integer): Integer;

implementation

type
  TIsRegisteredFunc = function(fn: PChar): LongInt; cdecl;
  TPurchaseNowFunc = function(hwnd: LongInt): LongInt; cdecl;
  TActivateLicenseNowFunc = function(hwnd: LongInt): LongInt; cdecl;

var
  IsRegistered: TIsRegisteredFunc = nil;
  PurchaseNow: TPurchaseNowFunc = nil;
  ActivateLicenseNow: TActivateLicenseNowFunc = nil;
  DLLHandle: LongInt = 0;

procedure InitDLL;
begin
end;

procedure EndDLL;
begin
end;

function SW_IsRegistered(fn: string): Integer;
begin
  InitDLL;
  if (DLLHandle <> 0) and (@IsRegistered <> nil) then
  begin
    Result := IsRegistered(PChar(fn));
    EndDLL;
  end
  else
    Result := 0;
end;

function SW_PurchaseNow(hwnd: Integer): Integer;
begin
  InitDLL;
  if (DLLHandle = 0) or (@PurchaseNow = nil) then
  begin
    Result := -1;
    Exit;
  end;
  Result := PurchaseNow(hwnd);
  EndDLL;
end;

function SW_ActivateLicenseNow(hwnd: Integer): Integer;
begin
  InitDLL;
  if (DLLHandle = 0) or (@ActivateLicenseNow = nil) then
  begin
    Result := -1;
    Exit;
  end;
  Result := ActivateLicenseNow(hwnd);
  EndDLL;
end;

end.
