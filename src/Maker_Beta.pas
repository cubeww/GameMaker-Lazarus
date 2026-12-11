unit Maker_Beta;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

type
  TBetaForm = class(TForm)
    Image1: TImage;
    TextMemo: TMemo;
    OKBtn: TButton;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  BetaForm: TBetaForm;

implementation

{$R *.lfm}

end.
