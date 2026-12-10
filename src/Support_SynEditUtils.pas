unit Support_SynEditUtils;

{$mode delphi}{$H+}

interface

uses
  SynEdit, SynEditKeyCmds;

procedure SetSystemKeystrokes(synEdit: TCustomSynEdit);
procedure SelectCurrentWord(synEdit: TCustomSynEdit);

implementation

uses
  Support_OS, Support_TextProcessing;

procedure SetSystemKeystrokes(synEdit: TCustomSynEdit);
var
  idx: Integer;
  k: TSynEditKeyStroke;
begin
  idx := synEdit.Keystrokes.FindCommand(ecUndo);
  if idx >= 0 then
  begin
    k := synEdit.Keystrokes[idx];
    k.Key := SYS_UNDOKEY;
    k.Shift := SYS_UNDOSHIFT;
  end;

  idx := synEdit.Keystrokes.FindCommand(ecRedo);
  if idx >= 0 then
  begin
    k := synEdit.Keystrokes[idx];
    k.Key := SYS_REDOKEY;
    k.Shift := SYS_REDOSHIFT;
  end;

  idx := synEdit.Keystrokes.FindCommand(ecCut);
  if idx >= 0 then
  begin
    k := synEdit.Keystrokes[idx];
    k.Key := SYS_CUTKEY;
    k.Shift := SYS_CUTSHIFT;
  end;

  idx := synEdit.Keystrokes.FindCommand(ecPaste);
  if idx >= 0 then
  begin
    k := synEdit.Keystrokes[idx];
    k.Key := SYS_PASTEKEY;
    k.Shift := SYS_PASTESHIFT;
  end;

  idx := synEdit.Keystrokes.FindCommand(ecCopy);
  if idx >= 0 then
  begin
    k := synEdit.Keystrokes[idx];
    k.Key := SYS_COPYKEY;
    k.Shift := SYS_COPYSHIFT;
  end;

  idx := synEdit.Keystrokes.FindCommand(ecSelectAll);
  if idx >= 0 then
  begin
    k := synEdit.Keystrokes[idx];
    k.Key := SYS_SELECTALL;
    k.Shift := SYS_SELECTALLSHIFT;
  end;
end;

procedure SelectCurrentWord(synEdit: TCustomSynEdit);
var
  pos: Integer;
begin
  pos := synEdit.SelStart - 1;
  if pos > Length(synEdit.Text) then
    pos := Length(synEdit.Text);
  while (pos >= 1) and IsNameChar(synEdit.Text[pos]) do
    Dec(pos);
  if (pos = 0) or (not IsNameChar(synEdit.Text[pos])) then
    Inc(pos);
  synEdit.SelStart := pos;
  if pos > Length(synEdit.Text) then
    pos := Length(synEdit.Text);
  while (pos >= 1) and (pos <= Length(synEdit.Text)) and IsNameChar(synEdit.Text[pos]) do
    Inc(pos);
  synEdit.SelEnd := pos;
end;

end.
