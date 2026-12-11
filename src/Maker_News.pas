unit Maker_News;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, ComCtrls,
  GM81_Compat;

type
  TNewsForm = class(TForm)
    NewsPanel1: TPanel;
    NewsBrowser: TWebBrowser;
    StatusBar1: TStatusBar;
    procedure FormShow(Sender: TObject);
    procedure OKBtnClick(Sender: TObject);
    procedure NewsCheckClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  NewsForm: TNewsForm;
  news_url: string = '';
  news_available: Boolean = False;
  news_force: Boolean = False;

function News_EncodeBase64(const S: AnsiString): AnsiString;
procedure News_Check;
procedure News_Show(Force: Boolean);

implementation

uses
  Support_File, Maker_License, Maker_Registration, Maker_Preferences;

{$R *.lfm}

const
  BASE64_TABLE: array[0..63] of AnsiChar =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

function News_EncodeBase64(const S: AnsiString): AnsiString;
var
  Len, Blocks, I, Rem: Integer;
  B0, B1, B2: Byte;
  OutIdx: Integer;
begin
  Len := Length(S);
  if Len = 0 then
  begin
    Result := '';
    Exit;
  end;
  Blocks := (Len + 2) div 3;
  SetLength(Result, Blocks * 4);
  OutIdx := 1;
  for I := 0 to Blocks - 1 do
  begin
    B0 := Ord(S[I * 3 + 1]);
    if I * 3 + 2 <= Len then
      B1 := Ord(S[I * 3 + 2])
    else
      B1 := 0;
    if I * 3 + 3 <= Len then
      B2 := Ord(S[I * 3 + 3])
    else
      B2 := 0;

    Result[OutIdx] := BASE64_TABLE[(B0 and $FC) shr 2];
    Result[OutIdx + 1] := BASE64_TABLE[((B0 and $03) shl 4) or ((B1 and $F0) shr 4)];
    Result[OutIdx + 2] := BASE64_TABLE[((B1 and $0F) shl 2) or ((B2 and $C0) shr 6)];
    Result[OutIdx + 3] := BASE64_TABLE[B2 and $3F];
    Inc(OutIdx, 4);
  end;

  Rem := Len mod 3;
  if Rem = 1 then
  begin
    Result[Length(Result) - 1] := '=';
    Result[Length(Result)] := '=';
  end
  else if Rem = 2 then
  begin
    Result[Length(Result)] := '=';
  end;
end;

procedure News_Check;
var
  MacAddr, LicenseStr, Payload, Encoded: AnsiString;
begin
  try
    MacAddr := AnsiString(License_GetMacAddress);
    LicenseStr := 'xxxxxxxxxxxxxxxx';
    Payload := '{ ';
    if Pro_Check then
    begin
      Payload := Payload + '"edition" : "standard",';
      LicenseStr := AnsiString(License_GetValue('Pass Phrase'));
    end
    else
    begin
      Payload := Payload + '"edition" : "lite",';
    end;
    Payload := Payload + ' "license" : "' + LicenseStr + '",';
    Payload := Payload + ' "ver" : "8.1.141",';
    Payload := Payload + ' "macAddress" : "' + MacAddr + '" }';
    Encoded := News_EncodeBase64(Payload);
    news_url := 'http://store.yoyogames.com/news?a=' + string(Encoded);
    news_available := True;
  except
    news_url := '';
    news_available := False;
  end;
end;

procedure News_Show(Force: Boolean);
begin
  if not news_available then
    News_Check;

  if Force or news_force or (not pref_nonews) then
  begin
    pref_newsdate := Round(Now);
    if news_available and (news_url <> '') then
    begin
      if pref_newsbrowser then
      begin
        File_ShellExecute('open', news_url, '', False);
      end
      else
      begin
        if NewsForm = nil then
          NewsForm := TNewsForm.Create(Application);
        NewsForm.Show;
      end;
    end
    else
      ShowMessage('No Game Maker news is currently available.');
  end;
end;

procedure TNewsForm.FormShow(Sender: TObject);
begin
  if news_available then
  begin
    ClientWidth := 512;
    ClientHeight := 512;
    NewsPanel1.Width := 512;
    NewsPanel1.Height := 512;
    NewsBrowser.Width := 512;
    NewsBrowser.Height := 512;
    NewsBrowser.Navigate(news_url);
  end;
end;

procedure TNewsForm.OKBtnClick(Sender: TObject);
begin
  Close;
end;

procedure TNewsForm.NewsCheckClick(Sender: TObject);
begin
end;

procedure TNewsForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
  NewsForm := nil;
end;

end.
