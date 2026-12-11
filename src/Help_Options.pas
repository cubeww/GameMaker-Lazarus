unit Help_Options;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, MOcomponents;

type
  THelpOptionsForm = class(TForm)
    OKBtn: TBitBtn;
    CancelBtn: TBitBtn;
    HelpSeparateCheck: TCheckBox;
    HelpPanel: TPanel;
    Label1: TLabel;
    HelpCaptionEdit: TEdit;
    PositionBox: TGroupBox;
    Label3: TLabel;
    Label2: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    HelpLeftValue: TValueEdit;
    HelpTopValue: TValueEdit;
    HelpWidthValue: TValueEdit;
    HelpHeightValue: TValueEdit;
    HelpBorderCheck: TCheckBox;
    HelpOnTopCheck: TCheckBox;
    HelpSizeableCheck: TCheckBox;
    HelpModalCheck: TCheckBox;
    procedure HelpSeparateCheckClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  HelpOptionsForm: THelpOptionsForm;

procedure Help_ShowOptions;

implementation

{$R *.lfm}

uses
  Help_Main;

procedure ChangeEnabled(en: Boolean);
var
  i: Integer;
begin
  for i := 0 to HelpOptionsForm.HelpPanel.ControlCount - 1 do
    HelpOptionsForm.HelpPanel.Controls[i].Enabled := en;
  for i := 0 to HelpOptionsForm.PositionBox.ControlCount - 1 do
    HelpOptionsForm.PositionBox.Controls[i].Enabled := en;
end;

procedure Help_ShowOptions;
begin
  HelpOptionsForm.HelpCaptionEdit.Text := helpopt_caption;
  HelpOptionsForm.HelpLeftValue.Value := helpopt_left;
  HelpOptionsForm.HelpTopValue.Value := helpopt_top;
  HelpOptionsForm.HelpWidthValue.Value := helpopt_width;
  HelpOptionsForm.HelpHeightValue.Value := helpopt_height;
  HelpOptionsForm.HelpSeparateCheck.Checked := not helpopt_mimic;
  HelpOptionsForm.HelpBorderCheck.Checked := helpopt_border;
  HelpOptionsForm.HelpSizeableCheck.Checked := helpopt_sizeable;
  HelpOptionsForm.HelpOnTopCheck.Checked := helpopt_ontop;
  HelpOptionsForm.HelpModalCheck.Checked := helpopt_modal;
  ChangeEnabled(HelpOptionsForm.HelpSeparateCheck.Checked);
  if HelpOptionsForm.ShowModal = mrOK then
  begin
    helpopt_caption := HelpOptionsForm.HelpCaptionEdit.Text;
    helpopt_left := HelpOptionsForm.HelpLeftValue.Value;
    helpopt_top := HelpOptionsForm.HelpTopValue.Value;
    helpopt_width := HelpOptionsForm.HelpWidthValue.Value;
    helpopt_height := HelpOptionsForm.HelpHeightValue.Value;
    helpopt_mimic := not HelpOptionsForm.HelpSeparateCheck.Checked;
    helpopt_border := HelpOptionsForm.HelpBorderCheck.Checked;
    helpopt_sizeable := HelpOptionsForm.HelpSizeableCheck.Checked;
    helpopt_ontop := HelpOptionsForm.HelpOnTopCheck.Checked;
    helpopt_modal := HelpOptionsForm.HelpModalCheck.Checked;
    Help_SetChanged;
  end;
end;

procedure THelpOptionsForm.HelpSeparateCheckClick(Sender: TObject);
begin
  ChangeEnabled(HelpSeparateCheck.Checked);
end;

end.
