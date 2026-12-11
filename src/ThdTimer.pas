unit ThdTimer;

{$mode delphi}{$H+}

interface

uses
  Classes, SysUtils, ExtCtrls;

type
  TThreadedTimer = class(TTimer)
  private
    FThreadPriority: TThreadPriority;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property ThreadPriority: TThreadPriority read FThreadPriority write FThreadPriority default tpNormal;
  end;

implementation

constructor TThreadedTimer.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FThreadPriority := tpNormal;
end;

end.
