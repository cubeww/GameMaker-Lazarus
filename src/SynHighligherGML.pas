unit SynHighligherGML;

{$mode delphi}{$H+}

interface

uses
  SysUtils, Classes, Controls, Graphics,
  SynEditTypes, SynEditHighlighter;

type
  TtkGMLTokenKind = (
    tkAsm, tkComment, tkDirective, tkIdentifier, tkKey, tkNull,
    tkNumber, tkSpace, tkString, tkSymbol, tkUnknown,
    tkObject, tkRoom, tkSprite, tkSound, tkBackground, tkScript,
    tkPath, tkFont, tkTimeline, tkLVariable, tkGVariable, tkFunction,
    tkConstant
  );

  TxtkGMLTokenKind = (
    xtkAdd, xtkAddAssign, xtkAnd, xtkAndAssign, xtkArrow, xtkAssign,
    xtkBitComplement, xtkBraceClose, xtkBraceOpen, xtkColon, xtkComma,
    xtkDecrement, xtkDivide, xtkDivideAssign, xtkEllipse, xtkGreaterThan,
    xtkGreaterThanEqual, xtkIncOr, xtkIncOrAssign, xtkIncrement, xtkLessThan,
    xtkLessThanEqual, xtkLogAnd, xtkLogComplement, xtkLogEqual, xtkLogOr,
    xtkMod, xtkModAssign, xtkMultiplyAssign, xtkNotEqual, xtkPoint, xtkQuestion,
    xtkRoundClose, xtkRoundOpen, xtkScopeResolution, xtkSemiColon, xtkShiftLeft,
    xtkShiftLeftAssign, xtkShiftRight, xtkShiftRightAssign, xtkSquareClose,
    xtkSquareOpen, xtkStar, xtkSubtract, xtkSubtractAssign, xtkXor,
    xtkXorAssign
  );

  TRangeState = (
    rsUnknown, rsAnsiC, rsAnsiCAsm, rsAnsiCAsmBlock, rsAsm,
    rsAsmBlock, rsDirective, rsDirectiveComment,
    rsAsmBlockString, rsAsmString, rsDirectiveString, rsString
  );

const
  SynGMLRangeToStringRange: array[TRangeState] of TRangeState = (
    rsString, rsString, rsString, rsString, rsAsmString,
    rsAsmBlockString, rsDirectiveString, rsString,
    rsAsmBlockString, rsAsmString, rsDirectiveString, rsString
  );

  SynGMLStringRangeToRange: array[TRangeState] of TRangeState = (
    rsUnknown, rsAnsiC, rsAnsiCAsm, rsAnsiCAsmBlock, rsAsm,
    rsAsmBlock, rsDirective, rsDirectiveComment,
    rsAsmBlock, rsAsm, rsDirective, rsUnknown
  );

type
  TProcTableProc = procedure of object;

  TSynGMLSyn = class(TSynCustomHighlighter)
  private
    fAsmStart: Boolean;
    fRange: TRangeState;
    fLine: PChar;
    fProcTable: array[#0..#255] of TProcTableProc;
    Run: LongInt;
    fStringLen: Integer;
    fToIdent: PChar;
    fTokenPos: Integer;
    FTokenID: TtkGMLTokenKind;
    FExtTokenID: TxtkGMLTokenKind;
    fLineNumber: Integer;
    fAsmAttri: TSynHighlighterAttributes;
    fCommentAttri: TSynHighlighterAttributes;
    fDirecAttri: TSynHighlighterAttributes;
    fIdentifierAttri: TSynHighlighterAttributes;
    fInvalidAttri: TSynHighlighterAttributes;
    fKeyAttri: TSynHighlighterAttributes;
    fNumberAttri: TSynHighlighterAttributes;
    fSpaceAttri: TSynHighlighterAttributes;
    fStringAttri: TSynHighlighterAttributes;
    fSymbolAttri: TSynHighlighterAttributes;
    fObjectAttri: TSynHighlighterAttributes;
    fRoomAttri: TSynHighlighterAttributes;
    fSpriteAttri: TSynHighlighterAttributes;
    fSoundAttri: TSynHighlighterAttributes;
    fBackgroundAttri: TSynHighlighterAttributes;
    fScriptAttri: TSynHighlighterAttributes;
    fPathAttri: TSynHighlighterAttributes;
    fFontAttri: TSynHighlighterAttributes;
    fTimelineAttri: TSynHighlighterAttributes;
    fLVariableAttri: TSynHighlighterAttributes;
    fGVariableAttri: TSynHighlighterAttributes;
    fFunctionAttri: TSynHighlighterAttributes;
    fConstantAttri: TSynHighlighterAttributes;
    procedure AnsiCProc;
    procedure AndSymbolProc;
    procedure AsciiCharProc;
    procedure AtSymbolProc;
    procedure BraceCloseProc;
    procedure BraceOpenProc;
    procedure CRProc;
    procedure ColonProc;
    procedure CommaProc;
    procedure DirectiveProc;
    procedure EqualProc;
    procedure GreaterProc;
    procedure IdentProc;
    procedure LFProc;
    procedure LowerProc;
    procedure MinusProc;
    procedure ModSymbolProc;
    procedure NotSymbolProc;
    procedure NullProc;
    procedure NumberProc;
    procedure OrSymbolProc;
    procedure PlusProc;
    procedure PointProc;
    procedure QuestionProc;
    procedure RoundCloseProc;
    procedure RoundOpenProc;
    procedure SemiColonProc;
    procedure SlashProc;
    procedure SpaceProc;
    procedure SquareCloseProc;
    procedure SquareOpenProc;
    procedure StarProc;
    procedure StringProc;
    procedure TildeProc;
    procedure XOrSymbolProc;
    procedure UnknownProc;
    function IdentKind(MayBe: PChar): TtkGMLTokenKind;
    procedure MakeMethodTables;
  protected
    function GetIdentChars: TSynIdentChars; override;
    function GetExtTokenID: TxtkGMLTokenKind;
  public
    class function GetCapabilities: TSynHighlighterCapabilities; override;
    class function GetLanguageName: string; override;
  public
    constructor Create(AOwner: TComponent); override;
    function GetDefaultAttribute(Index: integer): TSynHighlighterAttributes; override;
    function GetEol: Boolean; override;
    function GetRange: Pointer; override;
    function GetTokenID: TtkGMLTokenKind;
    procedure SetLine(const NewValue: String; LineNumber: Integer); override;
    function GetToken: String; override;
    procedure GetTokenEx(out TokenStart: PChar; out TokenLength: integer); override;
    function GetTokenAttribute: TSynHighlighterAttributes; override;
    function GetTokenKind: integer; override;
    function GetTokenPos: Integer; override;
    procedure Next; override;
    procedure SetRange(Value: Pointer); override;
    procedure ResetRange; override;
    function UseUserSettings(settingIndex: integer): boolean; override;
    property ExtTokenID: TxtkGMLTokenKind read GetExtTokenID;
  published
    property AsmAttri: TSynHighlighterAttributes read fAsmAttri write fAsmAttri;
    property CommentAttri: TSynHighlighterAttributes read fCommentAttri write fCommentAttri;
    property DirecAttri: TSynHighlighterAttributes read fDirecAttri write fDirecAttri;
    property IdentifierAttri: TSynHighlighterAttributes read fIdentifierAttri write fIdentifierAttri;
    property InvalidAttri: TSynHighlighterAttributes read fInvalidAttri write fInvalidAttri;
    property KeyAttri: TSynHighlighterAttributes read fKeyAttri write fKeyAttri;
    property NumberAttri: TSynHighlighterAttributes read fNumberAttri write fNumberAttri;
    property SpaceAttri: TSynHighlighterAttributes read fSpaceAttri write fSpaceAttri;
    property StringAttri: TSynHighlighterAttributes read fStringAttri write fStringAttri;
    property SymbolAttri: TSynHighlighterAttributes read fSymbolAttri write fSymbolAttri;
    property ObjectAttri: TSynHighlighterAttributes read fObjectAttri write fObjectAttri;
    property RoomAttri: TSynHighlighterAttributes read fRoomAttri write fRoomAttri;
    property SpriteAttri: TSynHighlighterAttributes read fSpriteAttri write fSpriteAttri;
    property SoundAttri: TSynHighlighterAttributes read fSoundAttri write fSoundAttri;
    property BackgroundAttri: TSynHighlighterAttributes read fBackgroundAttri write fBackgroundAttri;
    property ScriptAttri: TSynHighlighterAttributes read fScriptAttri write fScriptAttri;
    property PathAttri: TSynHighlighterAttributes read fPathAttri write fPathAttri;
    property FontAttri: TSynHighlighterAttributes read fFontAttri write fFontAttri;
    property TimelineAttri: TSynHighlighterAttributes read fTimelineAttri write fTimelineAttri;
    property LVariableAttri: TSynHighlighterAttributes read fLVariableAttri write fLVariableAttri;
    property GVariableAttri: TSynHighlighterAttributes read fGVariableAttri write fGVariableAttri;
    property FunctionAttri: TSynHighlighterAttributes read fFunctionAttri write fFunctionAttri;
    property ConstantAttri: TSynHighlighterAttributes read fConstantAttri write fConstantAttri;
  end;

function IsGMLKeyword(s: string): Boolean;

implementation

uses
  Object_Main, Room_Main, Sprite_Main, Sound_Main, Background_Main,
  Script_Main, Path_Main, Font_Main, TimeLine_Main,
  Code_Variable, Code_Function, Code_Constant;

var
  Identifiers: array[#0..#255] of ByteBool;
  mHashTable: array[#0..#255] of Integer;

procedure MakeIdentTable;
var
  I: Char;
begin
  for I := #0 to #255 do
  begin
    case I of
      '_', '0'..'9', 'a'..'z', 'A'..'Z': Identifiers[I] := True;
    else
      Identifiers[I] := False;
    end;
    if I in ['_', 'a'..'z', 'A'..'Z'] then
    begin
      if (I > #64) and (I < #91) then
        mHashTable[I] := Ord(I) - 64
      else if I > #96 then
        mHashTable[I] := Ord(I) - 95;
    end
    else
      mHashTable[I] := 0;
  end;
end;

function IsGMLKeyword(s: string): Boolean;
begin
  Result :=
    (s = 'begin') or
    (s = 'end') or
    (s = 'if') or
    (s = 'then') or
    (s = 'else') or
    (s = 'while') or
    (s = 'do') or
    (s = 'for') or
    (s = 'break') or
    (s = 'continue') or
    (s = 'with') or
    (s = 'until') or
    (s = 'repeat') or
    (s = 'exit') or
    (s = 'and') or
    (s = 'or') or
    (s = 'xor') or
    (s = 'not') or
    (s = 'return') or
    (s = 'mod') or
    (s = 'div') or
    (s = 'self') or
    (s = 'other') or
    (s = 'all') or
    (s = 'noone') or
    (s = 'global') or
    (s = 'local') or
    (s = 'switch') or
    (s = 'case') or
    (s = 'default') or
    (s = 'var') or
    (s = 'globalvar');
end;

{ TSynGMLSyn }

procedure TSynGMLSyn.MakeMethodTables;
var
  I: Char;
begin
  for I := #0 to #255 do
    case I of
      '&': fProcTable[I] := AndSymbolProc;
      #39: fProcTable[I] := AsciiCharProc;
      '@': fProcTable[I] := AtSymbolProc;
      '}': fProcTable[I] := BraceCloseProc;
      '{': fProcTable[I] := BraceOpenProc;
      #13: fProcTable[I] := CRProc;
      ':': fProcTable[I] := ColonProc;
      ',': fProcTable[I] := CommaProc;
      '#': fProcTable[I] := DirectiveProc;
      '=': fProcTable[I] := EqualProc;
      '>': fProcTable[I] := GreaterProc;
      '?': fProcTable[I] := QuestionProc;
      'A'..'Z', 'a'..'z', '_': fProcTable[I] := IdentProc;
      #10: fProcTable[I] := LFProc;
      '<': fProcTable[I] := LowerProc;
      '-': fProcTable[I] := MinusProc;
      '%': fProcTable[I] := ModSymbolProc;
      '!': fProcTable[I] := NotSymbolProc;
      #0: fProcTable[I] := NullProc;
      '0'..'9': fProcTable[I] := NumberProc;
      '|': fProcTable[I] := OrSymbolProc;
      '+': fProcTable[I] := PlusProc;
      '.': fProcTable[I] := PointProc;
      ')': fProcTable[I] := RoundCloseProc;
      '(': fProcTable[I] := RoundOpenProc;
      ';': fProcTable[I] := SemiColonProc;
      '/': fProcTable[I] := SlashProc;
      #1..#9, #11, #12, #14..#32: fProcTable[I] := SpaceProc;
      ']': fProcTable[I] := SquareCloseProc;
      '[': fProcTable[I] := SquareOpenProc;
      '*': fProcTable[I] := StarProc;
      #34: fProcTable[I] := StringProc;
      '~': fProcTable[I] := TildeProc;
      '^': fProcTable[I] := XOrSymbolProc;
    else
      fProcTable[I] := UnknownProc;
    end;
end;

constructor TSynGMLSyn.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  fAsmAttri := TSynHighlighterAttributes.Create('Assembler', 'Assembler');
  AddAttribute(fAsmAttri);

  fCommentAttri := TSynHighlighterAttributes.Create('Comment', 'Comment');
  fCommentAttri.Foreground := $008000;
  fCommentAttri.Style := [fsItalic];
  AddAttribute(fCommentAttri);

  fIdentifierAttri := TSynHighlighterAttributes.Create('Identifier', 'Identifier');
  AddAttribute(fIdentifierAttri);

  fInvalidAttri := TSynHighlighterAttributes.Create('Illegal Char', 'Illegal Char');
  AddAttribute(fInvalidAttri);

  fKeyAttri := TSynHighlighterAttributes.Create('Reserved word', 'Reserved word');
  fKeyAttri.Foreground := clBlack;
  fKeyAttri.Style := [fsBold];
  AddAttribute(fKeyAttri);

  fNumberAttri := TSynHighlighterAttributes.Create('Number', 'Number');
  AddAttribute(fNumberAttri);

  fSpaceAttri := TSynHighlighterAttributes.Create('Space', 'Space');
  fSpaceAttri.Foreground := clWindow;
  AddAttribute(fSpaceAttri);

  fStringAttri := TSynHighlighterAttributes.Create('String', 'String');
  AddAttribute(fStringAttri);

  fSymbolAttri := TSynHighlighterAttributes.Create('Symbol', 'Symbol');
  AddAttribute(fSymbolAttri);

  fDirecAttri := TSynHighlighterAttributes.Create('Preprocessor', 'Preprocessor');
  AddAttribute(fDirecAttri);

  fObjectAttri := TSynHighlighterAttributes.Create('Object', 'Object');
  fObjectAttri.Foreground := $800080;
  AddAttribute(fObjectAttri);

  fRoomAttri := TSynHighlighterAttributes.Create('Room', 'Room');
  fRoomAttri.Foreground := $800080;
  AddAttribute(fRoomAttri);

  fSpriteAttri := TSynHighlighterAttributes.Create('Sprite', 'Sprite');
  fSpriteAttri.Foreground := $800080;
  AddAttribute(fSpriteAttri);

  fSoundAttri := TSynHighlighterAttributes.Create('Sound', 'Sound');
  fSoundAttri.Foreground := $800080;
  AddAttribute(fSoundAttri);

  fBackgroundAttri := TSynHighlighterAttributes.Create('Background', 'Background');
  fBackgroundAttri.Foreground := $800080;
  AddAttribute(fBackgroundAttri);

  fScriptAttri := TSynHighlighterAttributes.Create('Script', 'Script');
  fScriptAttri.Foreground := $800080;
  AddAttribute(fScriptAttri);

  fPathAttri := TSynHighlighterAttributes.Create('Path', 'Path');
  fPathAttri.Foreground := $800080;
  AddAttribute(fPathAttri);

  fFontAttri := TSynHighlighterAttributes.Create('Font', 'Font');
  fFontAttri.Foreground := $800080;
  AddAttribute(fFontAttri);

  fTimelineAttri := TSynHighlighterAttributes.Create('Timeline', 'Timeline');
  fTimelineAttri.Foreground := $800080;
  AddAttribute(fTimelineAttri);

  fLVariableAttri := TSynHighlighterAttributes.Create('LVariable', 'LVariable');
  fLVariableAttri.Foreground := $FF0000;
  AddAttribute(fLVariableAttri);

  fGVariableAttri := TSynHighlighterAttributes.Create('GVariable', 'GVariable');
  fGVariableAttri.Foreground := $FF0000;
  AddAttribute(fGVariableAttri);

  fFunctionAttri := TSynHighlighterAttributes.Create('Function', 'Function');
  fFunctionAttri.Foreground := $DD0000;
  AddAttribute(fFunctionAttri);

  fConstantAttri := TSynHighlighterAttributes.Create('Constant', 'Constant');
  fConstantAttri.Foreground := $000080;
  AddAttribute(fConstantAttri);

  SetAttributesOnChange(DefHighlightChange);
  MakeMethodTables;
  fRange := rsUnknown;
  fAsmStart := False;
  fDefaultFilter := 'GML Files (*.gmk)|*.gmk';
end;

function TSynGMLSyn.IdentKind(MayBe: PChar): TtkGMLTokenKind;
var
  s: string;
  len: Integer;
begin
  fToIdent := MayBe;
  s := '';
  len := 0;
  while MayBe^ in ['0'..'9', 'A'..'Z', '_', 'a'..'z'] do
  begin
    s := s + MayBe^;
    Inc(MayBe);
    Inc(len);
  end;
  fStringLen := len;
  Result := tkIdentifier;
  if len > 0 then
  begin
    if IsGMLKeyword(s) then
      Result := tkKey
    else if Object_Find(s) >= 0 then
      Result := tkObject
    else if Room_Find(s) >= 0 then
      Result := tkRoom
    else if Sprite_Find(s) >= 0 then
      Result := tkSprite
    else if Sound_Find(s) >= 0 then
      Result := tkSound
    else if Background_Find(s) >= 0 then
      Result := tkBackground
    else if Script_Find(s) >= 0 then
      Result := tkScript
    else if Path_Find(s) >= 0 then
      Result := tkPath
    else if Font_Find(s) >= 0 then
      Result := tkFont
    else if TimeLine_Find(s) >= 0 then
      Result := tkTimeline
    else if Variable_Local_Exists(s) then
      Result := tkLVariable
    else if Variable_Global_Exists(s) then
      Result := tkGVariable
    else if Code_Function_Find_Simple(s) then
      Result := tkFunction
    else if Code_Constant_Find_Simple(s) then
      Result := tkConstant;
  end;
end;

procedure TSynGMLSyn.SetLine(const NewValue: String; LineNumber: Integer);
begin
  inherited;
  fLine := PChar(NewValue);
  Run := 0;
  fLineNumber := LineNumber;
  Next;
end;

procedure TSynGMLSyn.AnsiCProc;
begin
  fTokenID := tkComment;
  case fLine[Run] of
    #0:
      begin
        NullProc;
        Exit;
      end;
    #10:
      begin
        LFProc;
        Exit;
      end;
    #13:
      begin
        CRProc;
        Exit;
      end;
  end;

  while fLine[Run] <> #0 do
    case fLine[Run] of
      '*':
        if fLine[Run + 1] = '/' then
        begin
          Inc(Run, 2);
          if fRange = rsAnsiCAsm then
            fRange := rsAsm
          else if fRange = rsAnsiCAsmBlock then
            fRange := rsAsmBlock
          else if fRange = rsDirectiveComment then
            fRange := rsDirective
          else
            fRange := rsUnknown;
          Break;
        end
        else
          Inc(Run);
      #10: Break;
      #13: Break;
    else
      Inc(Run);
    end;
end;

procedure TSynGMLSyn.AndSymbolProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkAndAssign;
      end;
    '&':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkLogAnd;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkAnd;
    end;
  end;
end;

procedure TSynGMLSyn.AsciiCharProc;
begin
  fTokenID := tkString;
  repeat
    Inc(Run);
  until fLine[Run] in [#0, #10, #13, #39];
  if fLine[Run] = #39 then
    Inc(Run);
end;

procedure TSynGMLSyn.AtSymbolProc;
begin
  fTokenID := tkUnknown;
  Inc(Run);
end;

procedure TSynGMLSyn.BraceCloseProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkBraceClose;
  if fRange = rsAsmBlock then
    fRange := rsUnknown;
end;

procedure TSynGMLSyn.BraceOpenProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkBraceOpen;
  if fRange = rsAsm then
  begin
    fRange := rsAsmBlock;
    fAsmStart := True;
  end;
end;

procedure TSynGMLSyn.CRProc;
begin
  fTokenID := tkSpace;
  Inc(Run);
  if fLine[Run + 1] = #10 then
    Inc(Run);
end;

procedure TSynGMLSyn.ColonProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    ':':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkScopeResolution;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkColon;
    end;
  end;
end;

procedure TSynGMLSyn.CommaProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkComma;
end;

procedure TSynGMLSyn.DirectiveProc;
begin
  if fLine[Run] in [#0, #10, #13] then
  begin
    if (Run <= 0) or (fLine[Run - 1] <> '\') then
      fRange := rsUnknown;
    fProcTable[fLine[Run]];
  end
  else
  begin
    fTokenID := tkDirective;
    while True do
      case fLine[Run] of
        '/':
          begin
            if fLine[Run + 1] = '/' then
            begin
              fRange := rsUnknown;
              Exit;
            end;
            if fLine[Run + 1] = '*' then
            begin
              fRange := rsDirectiveComment;
              Exit;
            end;
            Inc(Run);
          end;
        '\':
          begin
            Inc(Run);
            if fLine[Run] in [#0, #10, #13] then
            begin
              fRange := rsDirective;
              Exit;
            end;
          end;
        #0, #10, #13:
          begin
            fRange := rsUnknown;
            Exit;
          end;
      else
        Inc(Run);
      end;
  end;
end;

procedure TSynGMLSyn.EqualProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkLogEqual;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkAssign;
    end;
  end;
end;

procedure TSynGMLSyn.GreaterProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkGreaterThanEqual;
      end;
    '>':
      begin
        if fLine[Run + 2] = '=' then
        begin
          Inc(Run, 3);
          FExtTokenID := xtkShiftRightAssign;
        end
        else
        begin
          Inc(Run, 2);
          FExtTokenID := xtkShiftRight;
        end;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkGreaterThan;
    end;
  end;
end;

procedure TSynGMLSyn.QuestionProc;
begin
  fTokenID := tkSymbol;
  FExtTokenID := xtkQuestion;
  Inc(Run);
end;

procedure TSynGMLSyn.IdentProc;
begin
  fTokenID := IdentKind(fLine + Run);
  Inc(Run, fStringLen);
  while Identifiers[fLine[Run]] do
    Inc(Run);
end;

procedure TSynGMLSyn.LFProc;
begin
  fTokenID := tkSpace;
  Inc(Run);
end;

procedure TSynGMLSyn.LowerProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkLessThanEqual;
      end;
    '<':
      begin
        if fLine[Run + 2] = '=' then
        begin
          Inc(Run, 3);
          FExtTokenID := xtkShiftLeftAssign;
        end
        else
        begin
          Inc(Run, 2);
          FExtTokenID := xtkShiftLeft;
        end;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkLessThan;
    end;
  end;
end;

procedure TSynGMLSyn.MinusProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkSubtractAssign;
      end;
    '-':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkDecrement;
      end;
    '>':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkArrow;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkSubtract;
    end;
  end;
end;

procedure TSynGMLSyn.ModSymbolProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkModAssign;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkMod;
    end;
  end;
end;

procedure TSynGMLSyn.NotSymbolProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkNotEqual;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkLogComplement;
    end;
  end;
end;

procedure TSynGMLSyn.NullProc;
begin
  fTokenID := tkNull;
end;

procedure TSynGMLSyn.NumberProc;
begin
  Inc(Run);
  fTokenID := tkNumber;
  while (fLine[Run] in ['0'..'9', '.', 'u', 'U', 'l', 'L', 'x', 'X',
                        'A'..'F', 'a'..'f']) and
        ((fLine[Run] <> '.') or (fLine[Run + 1] <> '.')) do
    Inc(Run);
end;

procedure TSynGMLSyn.OrSymbolProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkIncOrAssign;
      end;
    '|':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkLogOr;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkIncOr;
    end;
  end;
end;

procedure TSynGMLSyn.PlusProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkAddAssign;
      end;
    '+':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkIncrement;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkAdd;
    end;
  end;
end;

procedure TSynGMLSyn.PointProc;
begin
  fTokenID := tkSymbol;
  if (fLine[Run + 1] = '.') and (fLine[Run + 2] = '.') then
  begin
    Inc(Run, 3);
    FExtTokenID := xtkEllipse;
  end
  else
  begin
    Inc(Run);
    FExtTokenID := xtkPoint;
  end;
end;

procedure TSynGMLSyn.RoundCloseProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkRoundClose;
end;

procedure TSynGMLSyn.RoundOpenProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkRoundOpen;
end;

procedure TSynGMLSyn.SemiColonProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkSemiColon;
  if fRange = rsAsm then
    fRange := rsUnknown;
end;

procedure TSynGMLSyn.SlashProc;
begin
  case fLine[Run + 1] of
    '/':
      begin
        fTokenID := tkComment;
        Inc(Run, 2);
        while not (fLine[Run] in [#0, #10, #13]) do
          Inc(Run);
      end;
    '*':
      begin
        fTokenID := tkComment;
        if fRange = rsAsm then
          fRange := rsAnsiCAsm
        else if fRange = rsAsmBlock then
          fRange := rsAnsiCAsmBlock
        else if fRange <> rsDirectiveComment then
          fRange := rsAnsiC;
        Inc(Run, 2);
        while fLine[Run] <> #0 do
          case fLine[Run] of
            '*':
              if fLine[Run + 1] = '/' then
              begin
                Inc(Run, 2);
                if fRange = rsDirectiveComment then
                  fRange := rsDirective
                else if fRange = rsAnsiCAsm then
                  fRange := rsAsm
                else if fRange = rsAnsiCAsmBlock then
                  fRange := rsAsmBlock
                else
                  fRange := rsUnknown;
                Break;
              end
              else
                Inc(Run);
            #10, #13:
              begin
                if fRange = rsDirectiveComment then
                  fRange := rsAnsiC;
                Break;
              end;
          else
            Inc(Run);
          end;
      end;
    '=':
      begin
        Inc(Run, 2);
        fTokenID := tkSymbol;
        FExtTokenID := xtkDivideAssign;
      end;
  else
    begin
      Inc(Run);
      fTokenID := tkSymbol;
      FExtTokenID := xtkDivide;
    end;
  end;
end;

procedure TSynGMLSyn.SpaceProc;
begin
  Inc(Run);
  fTokenID := tkSpace;
  while fLine[Run] in [#1..#9, #11, #12, #14..#32] do
    Inc(Run);
end;

procedure TSynGMLSyn.SquareCloseProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkSquareClose;
end;

procedure TSynGMLSyn.SquareOpenProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkSquareOpen;
end;

procedure TSynGMLSyn.StarProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkMultiplyAssign;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkStar;
    end;
  end;
end;

procedure TSynGMLSyn.StringProc;
begin
  case fLine[Run] of
    #0:
      begin
        NullProc;
        Exit;
      end;
    #10:
      begin
        LFProc;
        Exit;
      end;
    #13:
      begin
        CRProc;
        Exit;
      end;
  end;
  fTokenID := tkString;
  if not ((fRange in [rsAsmBlockString, rsAsmString, rsDirectiveString, rsString])
          and (Run = 0) and (fLine[Run] = #34)) then
    repeat
      Inc(Run);
    until fLine[Run] in [#0, #10, #13, #34];
  if fLine[Run] = #34 then
  begin
    Inc(Run);
    fRange := SynGMLStringRangeToRange[fRange];
  end
  else
    fRange := SynGMLRangeToStringRange[fRange];
end;

procedure TSynGMLSyn.TildeProc;
begin
  Inc(Run);
  fTokenID := tkSymbol;
  FExtTokenID := xtkBitComplement;
end;

procedure TSynGMLSyn.XOrSymbolProc;
begin
  fTokenID := tkSymbol;
  case fLine[Run + 1] of
    '=':
      begin
        Inc(Run, 2);
        FExtTokenID := xtkXorAssign;
      end;
  else
    begin
      Inc(Run);
      FExtTokenID := xtkXor;
    end;
  end;
end;

procedure TSynGMLSyn.UnknownProc;
begin
  Inc(Run);
  while (fLine[Run] in [#128..#191]) or
        ((fLine[Run] <> #0) and (TMethod(fProcTable[fLine[Run]]).Code = @TSynGMLSyn.UnknownProc)) do
    Inc(Run);
  fTokenID := tkUnknown;
end;

procedure TSynGMLSyn.Next;
begin
  fAsmStart := False;
  fTokenPos := Run;
  case fRange of
    rsAnsiC, rsAnsiCAsm, rsAnsiCAsmBlock, rsDirectiveComment:
      AnsiCProc;
    rsAsmBlockString, rsAsmString, rsDirectiveString, rsString:
      StringProc;
    rsDirective:
      DirectiveProc;
  else
    begin
      fRange := rsUnknown;
      fProcTable[fLine[Run]];
    end;
  end;
end;

function TSynGMLSyn.GetDefaultAttribute(Index: integer): TSynHighlighterAttributes;
begin
  case Index of
    SYN_ATTR_COMMENT: Result := fCommentAttri;
    SYN_ATTR_IDENTIFIER: Result := fIdentifierAttri;
    SYN_ATTR_KEYWORD: Result := fKeyAttri;
    SYN_ATTR_STRING: Result := fStringAttri;
    SYN_ATTR_WHITESPACE: Result := fSpaceAttri;
  else
    Result := nil;
  end;
end;

function TSynGMLSyn.GetEol: Boolean;
begin
  Result := fTokenID = tkNull;
end;

function TSynGMLSyn.GetRange: Pointer;
begin
  Result := Pointer(PtrInt(fRange));
end;

function TSynGMLSyn.GetToken: String;
var
  Len: LongInt;
begin
  Result := '';
  Len := Run - fTokenPos;
  SetString(Result, fLine + fTokenPos, Len);
end;

procedure TSynGMLSyn.GetTokenEx(out TokenStart: PChar; out TokenLength: integer);
begin
  TokenLength := Run - fTokenPos;
  TokenStart := fLine + fTokenPos;
end;

function TSynGMLSyn.GetTokenID: TtkGMLTokenKind;
begin
  Result := fTokenID;
  if ((fRange = rsAsm) or (fRange = rsAsmBlock)) and (not fAsmStart)
    and (not (fTokenID in [tkComment, tkSpace, tkNull])) then
    Result := tkAsm;
end;

function TSynGMLSyn.GetExtTokenID: TxtkGMLTokenKind;
begin
  Result := FExtTokenID;
end;

function TSynGMLSyn.GetTokenAttribute: TSynHighlighterAttributes;
begin
  case fTokenID of
    tkAsm: Result := fAsmAttri;
    tkComment: Result := fCommentAttri;
    tkDirective: Result := fDirecAttri;
    tkIdentifier: Result := fIdentifierAttri;
    tkKey: Result := fKeyAttri;
    tkNumber: Result := fNumberAttri;
    tkSpace: Result := fSpaceAttri;
    tkString: Result := fStringAttri;
    tkSymbol: Result := fSymbolAttri;
    tkUnknown: Result := fInvalidAttri;
    tkObject: Result := fObjectAttri;
    tkRoom: Result := fRoomAttri;
    tkSprite: Result := fSpriteAttri;
    tkSound: Result := fSoundAttri;
    tkBackground: Result := fBackgroundAttri;
    tkScript: Result := fScriptAttri;
    tkPath: Result := fPathAttri;
    tkFont: Result := fFontAttri;
    tkTimeline: Result := fTimelineAttri;
    tkLVariable: Result := fLVariableAttri;
    tkGVariable: Result := fGVariableAttri;
    tkFunction: Result := fFunctionAttri;
    tkConstant: Result := fConstantAttri;
  else
    Result := nil;
  end;
end;

function TSynGMLSyn.GetTokenKind: integer;
begin
  Result := Ord(GetTokenID);
end;

function TSynGMLSyn.GetTokenPos: Integer;
begin
  Result := fTokenPos;
end;

procedure TSynGMLSyn.ResetRange;
begin
  fRange := rsUnknown;
end;

procedure TSynGMLSyn.SetRange(Value: Pointer);
begin
  fRange := TRangeState(PtrUInt(Value));
end;

function TSynGMLSyn.UseUserSettings(settingIndex: integer): boolean;
begin
  Result := False;
end;

function TSynGMLSyn.GetIdentChars: TSynIdentChars;
begin
  Result := ['_', '0'..'9', 'a'..'z', 'A'..'Z'];
end;

class function TSynGMLSyn.GetLanguageName: string;
begin
  Result := 'GML';
end;

class function TSynGMLSyn.GetCapabilities: TSynHighlighterCapabilities;
begin
  Result := inherited GetCapabilities + [hcUserSettings];
end;

initialization
  MakeIdentTable;
  RegisterPlaceableHighlighter(TSynGMLSyn);

end.
