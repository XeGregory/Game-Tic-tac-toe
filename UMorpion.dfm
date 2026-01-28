object FMorpion: TFMorpion
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu, biMinimize]
  BorderStyle = bsSingle
  Caption = 'Morpion'
  ClientHeight = 344
  ClientWidth = 378
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesktopCenter
  OnCreate = FormCreate
  TextHeight = 15
  object Game: TImage
    Left = 0
    Top = 0
    Width = 378
    Height = 344
    Align = alClient
    OnMouseDown = GameMouseDown
    ExplicitLeft = 88
    ExplicitTop = 40
    ExplicitWidth = 105
    ExplicitHeight = 105
  end
end
