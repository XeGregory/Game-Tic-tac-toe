unit UMorpion;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls;

type
  TFMorpion = class(TForm)
    Game: TImage;
    procedure FormCreate(Sender: TObject);
    procedure GameMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer);

  private { Déclarations privées }
    { Variables de jeu }
    // FBoard(i, j) : 0 = case vide, 1 = joueur X, 2 = joueur O
    FBoard: array [0 .. 2, 0 .. 2] of Integer;
    // FCurrentPlayer : 1 ou 2 pour un joueur actif, ou 0 lorsque la partie est terminée
    FCurrentPlayer: Integer;

    procedure ResetGame;
    procedure Redraw;
    // Dessine la grille et les coups en utilisant l'API GDI (grille centrée)
    procedure DrawBoardGDI(DC: HDC);
    procedure DrawMoveGDI(DC: HDC; Col, Row, Player: Integer);
    // Renvoie 0 si la partie continue, 1 ou 2 si le joueur X ou O gagne, 3 en cas d'égalité
    function CheckWinner: Integer;
    // Procédure qui fait jouer le coup du bot (joueur 2)
    procedure BotPlay;

  end;

var
  FMorpion: TFMorpion;

implementation

uses System.Math;

{$R *.dfm}

{ Réinitialise le plateau de jeu }
procedure TFMorpion.ResetGame;
var
  I, J: Integer;
begin
  for I := 0 to 2 do
    for J := 0 to 2 do
      FBoard[I, J] := 0;
end;

{ Redessine l'image en appelant DrawBoardGDI }
procedure TFMorpion.Redraw;
var
  DC: HDC;
begin
  DC := Game.Picture.Bitmap.Canvas.Handle;
  DrawBoardGDI(DC);
  Game.Invalidate;
end;

{ Dessine la grille centrée dans Image1 et les coups déjà joués }
procedure TFMorpion.DrawBoardGDI(DC: HDC);
var
  GridSize, CellSize, OffsetX, OffsetY: Integer;
  Pen, oldPen: HPEN;
  Brush: HBRUSH;
  I, J: Integer;
  RectArea: TRect;
begin
  // Calcul de la taille de la grille (un carré) et de ses offsets
  GridSize := Min(Game.Width, Game.Height);
  CellSize := GridSize div 3;
  OffsetX := (Game.Width - GridSize) div 2;
  OffsetY := (Game.Height - GridSize) div 2;

  // Remplir le fond
  Brush := CreateSolidBrush(RGB(20, 189, 172));
  RectArea := Rect(0, 0, Game.Width, Game.Height);
  FillRect(DC, RectArea, Brush);
  DeleteObject(Brush);

  // Dessiner les lignes de la grille
  Pen := CreatePen(PS_SOLID, 6, RGB(13, 161, 146));
  oldPen := SelectObject(DC, Pen);
  // Tracer les lignes verticales et horizontales
  for I := 1 to 2 do
  begin
    MoveToEx(DC, OffsetX + I * CellSize, OffsetY, nil);
    LineTo(DC, OffsetX + I * CellSize, OffsetY + GridSize);
    MoveToEx(DC, OffsetX, OffsetY + I * CellSize, nil);
    LineTo(DC, OffsetX + GridSize, OffsetY + I * CellSize);
  end;
  SelectObject(DC, oldPen);
  DeleteObject(Pen);

  // Redessiner les coups déjà joués
  for I := 0 to 2 do
    for J := 0 to 2 do
      if FBoard[I, J] <> 0 then
        DrawMoveGDI(DC, I, J, FBoard[I, J]);
end;

{ Dessine un coup dans la cellule (Col, Row) :
  - Si Player = 1, dessine un "X"
  - Si Player = 2, dessine un "O" }
procedure TFMorpion.DrawMoveGDI(DC: HDC; Col, Row, Player: Integer);
var
  GridSize, CellSize, OffsetX, OffsetY, X, Y, Margin: Integer;
  Pen, oldPen: HPEN;
  oldBrush: HBRUSH;
begin
  GridSize := Min(Game.Width, Game.Height);
  CellSize := GridSize div 3;
  OffsetX := (Game.Width - GridSize) div 2;
  OffsetY := (Game.Height - GridSize) div 2;
  X := OffsetX + Col * CellSize;
  Y := OffsetY + Row * CellSize;

  Margin := CellSize div 4;

  if Player = 1 then
  begin
    Pen := CreatePen(PS_SOLID, 10, RGB(84, 84, 84));
    oldPen := SelectObject(DC, Pen);
    MoveToEx(DC, X + Margin, Y + Margin, nil);
    LineTo(DC, X + CellSize - Margin, Y + CellSize - Margin);
    MoveToEx(DC, X + CellSize - Margin, Y + Margin, nil);
    LineTo(DC, X + Margin, Y + CellSize - Margin);
    SelectObject(DC, oldPen);
    DeleteObject(Pen);
  end
  else if Player = 2 then
  begin
    Pen := CreatePen(PS_SOLID, 10, RGB(242, 235, 211));
    oldPen := SelectObject(DC, Pen);
    oldBrush := SelectObject(DC, GetStockObject(NULL_BRUSH));
    Ellipse(DC, X + Margin, Y + Margin, X + CellSize - Margin, Y + CellSize - Margin);
    SelectObject(DC, oldBrush);
    SelectObject(DC, oldPen);
    DeleteObject(Pen);
  end;
end;

{ Vérifie si la partie est terminée :
  - Renvoie 0 si la partie continue ;
  - Renvoie 1 ou 2 si le joueur X ou le joueur O gagne ;
  - Renvoie 3 en cas d'égalité }
function TFMorpion.CheckWinner: Integer;
var
  I, J: Integer;
begin
  for I := 0 to 2 do
  begin
    if (FBoard[I, 0] <> 0) and (FBoard[I, 0] = FBoard[I, 1]) and (FBoard[I, 1] = FBoard[I, 2]) then
      Exit(FBoard[I, 0]);
    if (FBoard[0, I] <> 0) and (FBoard[0, I] = FBoard[1, I]) and (FBoard[1, I] = FBoard[2, I]) then
      Exit(FBoard[0, I]);
  end;
  if (FBoard[0, 0] <> 0) and (FBoard[0, 0] = FBoard[1, 1]) and (FBoard[1, 1] = FBoard[2, 2]) then
    Exit(FBoard[0, 0]);
  if (FBoard[2, 0] <> 0) and (FBoard[2, 0] = FBoard[1, 1]) and (FBoard[1, 1] = FBoard[0, 2]) then
    Exit(FBoard[2, 0]);
  for I := 0 to 2 do
    for J := 0 to 2 do
      if FBoard[I, J] = 0 then
        Exit(0);
  Result := 3; // Égalité
end;

{ Procédure du bot pour jouer un coup simple (joue le premier coup libre) }
procedure TFMorpion.BotPlay;
var
  I, J, Winner, Idx: Integer;
  CandidateMoves: array of TPoint;
  ErrorChance: Single;
begin
  // Définir une marge d'erreur 50%
  ErrorChance := 0.50;
  if Random < ErrorChance then
  begin
    SetLength(CandidateMoves, 0);
    for I := 0 to 2 do
      for J := 0 to 2 do
        if FBoard[I, J] = 0 then
        begin
          SetLength(CandidateMoves, Length(CandidateMoves) + 1);
          CandidateMoves[High(CandidateMoves)] := Point(I, J);
        end;
    if Length(CandidateMoves) > 0 then
    begin
      Idx := Random(Length(CandidateMoves));
      with CandidateMoves[Idx] do
        FBoard[X, Y] := 2;
    end;
    Redraw;
    Winner := CheckWinner;
    if Winner <> 0 then
    begin
      if Winner = 3 then
        Caption := 'Égalité !'
      else if Winner = 1 then
        Caption := 'Le joueur X a gagné !'
      else if Winner = 2 then
        Caption := 'Le joueur O a gagné !';
      FCurrentPlayer := 0;
    end
    else
      FCurrentPlayer := 1;
    Exit;
  end;

  // Sinon, appliquer la stratégie mixte avec composante aléatoire déjà mise en place

  // 1. Vérifier si le bot peut gagner en un coup
  SetLength(CandidateMoves, 0);
  for I := 0 to 2 do
    for J := 0 to 2 do
      if FBoard[I, J] = 0 then
      begin
        FBoard[I, J] := 2; // Simulation du coup du bot
        if CheckWinner = 2 then
        begin
          SetLength(CandidateMoves, Length(CandidateMoves) + 1);
          CandidateMoves[High(CandidateMoves)] := Point(I, J);
        end;
        FBoard[I, J] := 0; // Annuler la simulation
      end;

  if Length(CandidateMoves) > 0 then
  begin
    Idx := Random(Length(CandidateMoves));
    with CandidateMoves[Idx] do
      FBoard[X, Y] := 2;
  end
  else
  begin
    // 2. Bloquer le joueur humain s'il peut gagner
    SetLength(CandidateMoves, 0);
    for I := 0 to 2 do
      for J := 0 to 2 do
        if FBoard[I, J] = 0 then
        begin
          FBoard[I, J] := 1;
          if CheckWinner = 1 then
          begin
            SetLength(CandidateMoves, Length(CandidateMoves) + 1);
            CandidateMoves[High(CandidateMoves)] := Point(I, J);
          end;
          FBoard[I, J] := 0;
        end;

    if Length(CandidateMoves) > 0 then
    begin
      Idx := Random(Length(CandidateMoves));
      with CandidateMoves[Idx] do
        FBoard[X, Y] := 2;
    end
    else
    begin
      // 3. Jouer au centre si libre
      if FBoard[1, 1] = 0 then
        FBoard[1, 1] := 2
      else
      begin
        // 4. Préférer les coins disponibles
        SetLength(CandidateMoves, 0);
        if FBoard[0, 0] = 0 then
        begin
          SetLength(CandidateMoves, Length(CandidateMoves) + 1);
          CandidateMoves[High(CandidateMoves)] := Point(0, 0);
        end;
        if FBoard[0, 2] = 0 then
        begin
          SetLength(CandidateMoves, Length(CandidateMoves) + 1);
          CandidateMoves[High(CandidateMoves)] := Point(0, 2);
        end;
        if FBoard[2, 0] = 0 then
        begin
          SetLength(CandidateMoves, Length(CandidateMoves) + 1);
          CandidateMoves[High(CandidateMoves)] := Point(2, 0);
        end;
        if FBoard[2, 2] = 0 then
        begin
          SetLength(CandidateMoves, Length(CandidateMoves) + 1);
          CandidateMoves[High(CandidateMoves)] := Point(2, 2);
        end;
        if Length(CandidateMoves) > 0 then
        begin
          Idx := Random(Length(CandidateMoves));
          with CandidateMoves[Idx] do
            FBoard[X, Y] := 2;
        end
        else
        begin
          // 5. Sinon, choisir aléatoirement parmi toutes les cases libres restantes.
          SetLength(CandidateMoves, 0);
          for I := 0 to 2 do
            for J := 0 to 2 do
              if FBoard[I, J] = 0 then
              begin
                SetLength(CandidateMoves, Length(CandidateMoves) + 1);
                CandidateMoves[High(CandidateMoves)] := Point(I, J);
              end;
          if Length(CandidateMoves) > 0 then
          begin
            Idx := Random(Length(CandidateMoves));
            with CandidateMoves[Idx] do
              FBoard[X, Y] := 2;
          end;
        end;
      end;
    end;
  end;

  Redraw;
  Winner := CheckWinner;
  if Winner <> 0 then
  begin
    if Winner = 3 then
      Caption := 'Égalité !'
    else if Winner = 1 then
      Caption := 'Le joueur X a gagné !'
    else if Winner = 2 then
      Caption := 'Le joueur O a gagné !';
    FCurrentPlayer := 0;
  end
  else
    FCurrentPlayer := 1;
end;

procedure TFMorpion.FormCreate(Sender: TObject);
begin
  Game.Picture.Bitmap.Width := Game.Width;
  Game.Picture.Bitmap.Height := Game.Height;
  FCurrentPlayer := 1; // Le joueur humain commence
  ResetGame;
  Redraw;
end;

procedure TFMorpion.GameMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  GridSize, CellSize, OffsetX, OffsetY, Col, Row, Winner: Integer;
begin
  // Si la partie est terminée, un clic réinitialise le jeu
  if FCurrentPlayer = 0 then
  begin
    ResetGame;
    Redraw;
    Caption := 'Morpion';
    FCurrentPlayer := 1;
    Exit;
  end;

  GridSize := Min(Game.Width, Game.Height);
  CellSize := GridSize div 3;
  OffsetX := (Game.Width - GridSize) div 2;
  OffsetY := (Game.Height - GridSize) div 2;
  Col := (X - OffsetX) div CellSize;
  Row := (Y - OffsetY) div CellSize;

  if (Col in [0 .. 2]) and (Row in [0 .. 2]) then
  begin
    if FBoard[Col, Row] = 0 then
    begin
      // Le joueur humain (X) joue
      FBoard[Col, Row] := FCurrentPlayer;
      Redraw;
      Winner := CheckWinner;
      if Winner <> 0 then
      begin
        if Winner = 3 then
          Caption := 'Égalité !'
        else if Winner = 1 then
          Caption := 'Le joueur X a gagné !'
        else if Winner = 2 then
          Caption := 'Le joueur O a gagné !';
        FCurrentPlayer := 0;
        Exit;
      end
      else
      begin
        // Changement de joueur : c'est maintenant le tour du bot (O)
        FCurrentPlayer := 2;
        BotPlay;
      end;
    end;
  end;
end;

end.
