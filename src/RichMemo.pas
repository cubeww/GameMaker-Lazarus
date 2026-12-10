unit RichMemo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Controls, StdCtrls, Clipbrd;

type
  TIntFontParams = record
    Name: string;
    Size: Integer;
    Color: TColor;
    Style: TFontStyles;
    HasBkClr: Boolean;
    BkColor: TColor;
  end;

  TFontParams = TIntFontParams;

  TCustomRichMemo = class(TCustomMemo)
  private
    FHideSelection: Boolean;
    FFontParams: TFontParams;
  protected
    procedure SetHideSelection(AValue: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    function LoadRichText(Source: TStream): Boolean; virtual;
    function SaveRichText(Dest: TStream): Boolean; virtual;
    function GetTextAttributes(TextStart: Integer; var TextParams: TFontParams): Boolean; virtual;
    procedure SetTextAttributes(TextStart, TextLen: Integer; const TextParams: TFontParams); virtual;
    function GetStyleRange(CharOfs: Integer; var RangeStart, RangeLen: Integer): Boolean; virtual;
    procedure CopyToClipboard; override;
    procedure CutToClipboard; override;
    procedure PasteFromClipboard; override;
    property HideSelection: Boolean read FHideSelection write SetHideSelection default True;
  end;

  TRichMemo = class(TCustomRichMemo)
  published
    property Align;
    property Alignment;
    property Anchors;
    property BidiMode;
    property BorderSpacing;
    property BorderStyle;
    property Color;
    property Constraints;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property HideSelection;
    property Lines;
    property MaxLength;
    property OnChange;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEditingDone;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnStartDrag;
    property OnUTF8KeyPress;
    property ParentBidiMode;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ReadOnly;
    property ScrollBars;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    property WantReturns;
    property WantTabs;
    property WordWrap;
  end;

implementation

{ TCustomRichMemo }

constructor TCustomRichMemo.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHideSelection := True;
  FFontParams.Name := Font.Name;
  FFontParams.Size := Font.Size;
  FFontParams.Color := Font.Color;
  FFontParams.Style := Font.Style;
  FFontParams.HasBkClr := False;
  FFontParams.BkColor := Color;
end;

procedure TCustomRichMemo.SetHideSelection(AValue: Boolean);
begin
  FHideSelection := AValue;
end;

function TCustomRichMemo.LoadRichText(Source: TStream): Boolean;
var
  S: string;
  Len: Int64;
begin
  Result := False;
  if Source = nil then Exit;
  try
    Len := Source.Size - Source.Position;
    SetLength(S, Len);
    if Len > 0 then
      Source.ReadBuffer(S[1], Len);
    Lines.Text := S;
    Result := True;
  except
    Result := False;
  end;
end;

function TCustomRichMemo.SaveRichText(Dest: TStream): Boolean;
var
  S: string;
begin
  Result := False;
  if Dest = nil then Exit;
  try
    S := Lines.Text;
    if Length(S) > 0 then
      Dest.WriteBuffer(S[1], Length(S));
    Result := True;
  except
    Result := False;
  end;
end;

function TCustomRichMemo.GetTextAttributes(TextStart: Integer; var TextParams: TFontParams): Boolean;
begin
  TextParams := FFontParams;
  if TextParams.Name = '' then
    TextParams.Name := Font.Name;
  if TextParams.Size = 0 then
    TextParams.Size := Font.Size;
  Result := True;
end;

procedure TCustomRichMemo.SetTextAttributes(TextStart, TextLen: Integer; const TextParams: TFontParams);
begin
  FFontParams := TextParams;
  if TextParams.Name <> '' then
    Font.Name := TextParams.Name;
  if TextParams.Size > 0 then
    Font.Size := TextParams.Size;
  Font.Color := TextParams.Color;
  Font.Style := TextParams.Style;
end;

function TCustomRichMemo.GetStyleRange(CharOfs: Integer; var RangeStart, RangeLen: Integer): Boolean;
begin
  RangeStart := 0;
  RangeLen := Length(Text);
  Result := True;
end;

procedure TCustomRichMemo.CopyToClipboard;
begin
  inherited CopyToClipboard;
end;

procedure TCustomRichMemo.CutToClipboard;
begin
  inherited CutToClipboard;
end;

procedure TCustomRichMemo.PasteFromClipboard;
begin
  inherited PasteFromClipboard;
end;

end.
