unit uFrmMain;

interface

uses
  uCola,
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Menus;

type
  TForm1 = class(TForm)
    MainMenu: TMainMenu;
    Juego1: TMenuItem;
    Jugar: TMenuItem;
    N1: TMenuItem;
    Salir: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure JugarClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure SalirClick(Sender: TObject);
  private
    User        : PCB;      // Personaje del usuario
    Q           : Cola;     // Cola del Planificador
    Estado      : Integer;  // 0=Jugando, 1=ganar, 2=perder


    BalasActivas: Integer;             // limite 9 balas
    NavesVivas  : Integer;             //cuantos enemigos quedan
    PosEnemigos : Array[1..3] of PCB;  // para detectar colisiones

    procedure InitJuego();
    procedure cicloJuego;
    procedure Planificador;

    procedure moverNave(PRUN:PCB);
    procedure moverBalaU(PRUN:PCB);
    procedure moverBalaN(PRUN:PCB);

    procedure Dibujar(P:PCB);
    procedure Borrar(P:PCB);
    procedure Rectangulo(x,y, Ancho, Alto, Color : Integer);

    function MaxX : Integer;
    function MaxY : Integer;
    function HayColision(A, B: PCB): Boolean;
    procedure FinDelJuego(Mensaje: String);
  public

  end;

var
  Form1: TForm1;

implementation
{$R *.dfm}

procedure TForm1.FormCreate(Sender: TObject);
begin
  Q := Cola.Create;
  Randomize;
  DoubleBuffered := True; // Evita el parpadeo
  Color := clBlack;
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  B,B2,B3 : PCB;

begin
  if Estado <> 0 then Exit;

  case Key of
    VK_LEFT : Begin
       Borrar(User);
       User.x := User.x - 10;
       if User.x < 0 then User.x := 0;
       Dibujar(User);
    End;

    VK_RIGHT : Begin
       Borrar(User);
       User.x := User.x + 10;
       if User.x > MaxX then User.x := MaxX-User.Ancho;
       Dibujar(User);
    End;

    VK_UP: Begin
      Borrar(User);
      User.y := User.y - 10;
      if User.y < (MaxY div 2) then
         User.y := (MaxY div 2);
      Dibujar(User);
    End;

    VK_DOWN: Begin
      Borrar(User);
      User.y := User.y + 10;
      if User.y > MaxY - User.Alto then
         User.y := MaxY - User.Alto;
      Dibujar(User);
    End;

    VK_SPACE : Begin
       if BalasActivas < 9 then
       begin
         B.Tipo:= BALAU;
         B.Color:= clYellow;
         B.ancho:= 5;
         B.Alto:= 15;
         B.y:= user.y - B.alto;
         B.x:= user.x + (user.Ancho div 2); // Bala centrada
         B.Hora:= GetTickCount;
         B.Retardo := 20;
         B.Dir:=1;
         Dibujar(B);
         Q.Meter(B);



         B2.Tipo:=BALAU;
         B2.Color:=clRed;
         B2.Ancho:=15;
         B2.Alto:=5;
         B2.x:=user.x;
         B2.y:=user.y-b.alto;
         B2.Hora:=GetTickCount;
         B2.Retardo:=20;
         B2.Dir:=0;
         Dibujar(B2);
         Q.Meter(B2);


         B3.Tipo:=BALAU;
         B3.Color:=clRed;
         B3.Ancho:=15;
         B3.Alto:=5;
         B3.x:=user.x+user.Ancho;
         B3.y:=user.y-b.alto;
         B3.Hora:=GetTickCount;
         B3.Retardo:=20;
         B3.Dir:=2;
         Dibujar(B3);
         Q.Meter(B3);

         Inc(BalasActivas);
       end;
    End;
  end;
end;

procedure TForm1.InitJuego;
var
  i: Integer;
begin
  Q.Init;
  Canvas.Brush.Color := clBlack;
  Canvas.FillRect(ClientRect);

  Estado := 0;
  BalasActivas := 0;
  NavesVivas := 3;

  // Usuario
  user.Tipo  := -1;
  user.Ancho := 40;
  user.Alto  := 20;
  user.Color := clLime;
  user.x := 10;
  user.y := MaxY - user.Alto - 10;
  Dibujar(user);

  PosEnemigos[1].PID   := 1;
  PosEnemigos[1].Tipo  := NAVE;
  PosEnemigos[1].Ancho := 30;
  PosEnemigos[1].Alto  := 40;
  PosEnemigos[1].Color := clRed;
  PosEnemigos[1].x     := 10;
  PosEnemigos[1].y     := MaxY div 2;
  PosEnemigos[1].Hora  := GetTickCount();
  PosEnemigos[1].Retardo := 30;
  PosEnemigos[1].Dir   := 2; //2=Arriba, 3=Abajo
  Q.Meter(PosEnemigos[1]);

  // centro arriba
  PosEnemigos[2].PID   := 2;
  PosEnemigos[2].Tipo  := NAVE;
  PosEnemigos[2].Ancho := 40;
  PosEnemigos[2].Alto  := 30;
  PosEnemigos[2].Color := clFuchsia;
  PosEnemigos[2].x     := (MaxX div 2) - 20;
  PosEnemigos[2].y     := 10;
  PosEnemigos[2].Hora  := GetTickCount();
  PosEnemigos[2].Retardo := 40;
  PosEnemigos[2].Dir   := 0; // 0=Derecha, 1=Izquierda
  Q.Meter(PosEnemigos[2]);

  // Derecha
  PosEnemigos[3].PID   := 3;
  PosEnemigos[3].Tipo  := NAVE;
  PosEnemigos[3].Ancho := 30;
  PosEnemigos[3].Alto  := 40;
  PosEnemigos[3].Color := clRed;
  PosEnemigos[3].x     := MaxX - 40;
  PosEnemigos[3].y     := MaxY div 2;
  PosEnemigos[3].Hora  := GetTickCount();
  PosEnemigos[3].Retardo := 30;
  PosEnemigos[3].Dir   := 3; // Empieza bajando
  Q.Meter(PosEnemigos[3]);
end;

procedure TForm1.JugarClick(Sender: TObject);
begin
  InitJuego();
  cicloJuego();
end;

procedure TForm1.SalirClick(Sender: TObject);
begin
  Estado := -1;
  Application.Terminate;
end;

procedure TForm1.cicloJuego;
begin
  while (Estado = 0) do
  begin
    Application.ProcessMessages();
    Planificador();
    Sleep(1);
  end;
end;

procedure TForm1.Planificador;
var
  PRUN : PCB;
begin
  if Q.Length = 0 then Exit;

  PRUN := Q.Sacar();

  if PRUN.Hora + PRUN.Retardo > GetTickCount() then
     Q.Meter(PRUN)
  else
     case PRUN.Tipo of
       NAVE  : moverNave(PRUN);
       BALAN : moverBalaN(PRUN);
       BALAU : moverBalaU(PRUN);
     end;
end;

procedure TForm1.moverBalaN(PRUN: PCB);
begin
  Borrar(PRUN);


  if PRUN.Dir = 0 then
     PRUN.x := PRUN.x + 8
  else if PRUN.Dir = 1 then
     PRUN.y := PRUN.y + 8
  else if PRUN.Dir = 2 then
     PRUN.x := PRUN.x - 8;

  if HayColision(PRUN, User) then
  begin
    FinDelJuego('¡Te han disparado! Fin del juego.');
    Exit;
  end;

  // la bala salio de la pantalla
  if (PRUN.y < MaxY) and (PRUN.x > 0) and (PRUN.x < MaxX) then
  begin
      Dibujar(PRUN);
      PRUN.Hora := GetTickCount;
      Q.Meter(PRUN);
  end;
end;

procedure TForm1.moverBalaU(PRUN: PCB);
var
  i: Integer;
  Golpe: Boolean;
begin
  Borrar(PRUN);
  if PRUN.Dir =1 then  //para que las balas de los lados salgan en diagonal borrar el if
     PRUN.y := PRUN.y - 8;

  if PRUN.Dir = 0 then
     PRUN.x := PRUN.x - 5
  else if PRUN.Dir = 2 then
     PRUN.x := PRUN.x + 5;

  Golpe := False;

  for i := 1 to 3 do
  begin
    if (PosEnemigos[i].Tipo = NAVE) and HayColision(PRUN, PosEnemigos[i]) then
    begin
       Borrar(PosEnemigos[i]);
       PosEnemigos[i].Tipo := -1; // Marcar como muerta

       Dec(NavesVivas);
       Golpe := True;
       Dec(BalasActivas);

       if NavesVivas = 0 then
          FinDelJuego('¡Victoria! Eliminaste a todos.');

       Break;
    end;
  end;

  if Golpe then Exit;

  if (PRUN.y > 0) and (PRUN.x > 0) and (PRUN.x < MaxX) then
  begin
     Dibujar(PRUN);
     PRUN.Hora := GetTickCount;
     Q.Meter(PRUN);
  end
  else
  begin
    Dec(BalasActivas);
  end;
end;

function TForm1.HayColision(A, B: PCB): Boolean;
begin
  Result := (A.x < B.x + B.Ancho) and
            (A.x + A.Ancho > B.x) and
            (A.y < B.y + B.Alto) and
            (A.y + A.Alto > B.y);
end;

procedure TForm1.moverNave(PRUN: PCB);
var
  B : PCB;
begin
  // Si la nave está muerta no crear nuevas balas obviaso pa
  if (PRUN.PID >= 1) and (PosEnemigos[PRUN.PID].Tipo = -1) then
  begin
     Borrar(PRUN);
     Exit;
  end;

  Borrar(PRUN);

  //nave de la izquierda
  if (PRUN.PID = 2) then
  begin
    if PRUN.Dir = 0 then PRUN.x := PRUN.x + 5 else PRUN.x := PRUN.x - 5;
    if PRUN.x >= (MaxX - PRUN.Ancho) then PRUN.Dir := 1;
    if PRUN.x <= 0 then PRUN.Dir := 0;
  end;

  //nave del centro
  if (PRUN.PID = 1) then
  begin
    if PRUN.Dir = 2 then PRUN.y := PRUN.y - 5 else PRUN.y := PRUN.y + 5; // 2=Arriba, 3=Abajo
    if PRUN.y <= 0 then PRUN.Dir := 3;
    if PRUN.y >= (MaxY div 2) then PRUN.Dir := 2;
  end;

  //nave derecha
  if (PRUN.PID = 3) then
  begin
    if PRUN.Dir = 2 then PRUN.y := PRUN.y - 5 else PRUN.y := PRUN.y + 5;
    if PRUN.y <= 0 then PRUN.Dir := 3;
    if PRUN.y >= (MaxY div 2) then PRUN.Dir := 2;
  end;

  Dibujar(PRUN);
  PRUN.Hora := GetTickCount;

  if (PRUN.PID >= 1) and (PRUN.PID <= 3) then
     PosEnemigos[PRUN.PID] := PRUN;

  Q.Meter(PRUN);

  if Random(40) = 0 then
  begin
     B.Tipo:= BALAN;
     B.Color:= clWhite;
     B.ancho:= 6;
     B.Alto:= 15;
     B.Retardo:= 20;
     B.Hora:= GetTickCount;


     if (PRUN.PID = 1) then // Izquierda dispara a la derecha
     begin
       B.x   := PRUN.x + PRUN.Ancho + 2;
       B.y   := PRUN.y + (PRUN.Alto div 2);
       B.Dir := 0;
       B.Ancho := 15; B.Alto := 6;
     end;

     if (PRUN.PID = 2) then // centro dispara hacia abajo
     begin
       B.x   := PRUN.x + (PRUN.Ancho div 2);
       B.y   := PRUN.y + PRUN.Alto + 2;
       B.Dir := 1;
       B.Ancho := 6; B.Alto := 15;
     end;

     if (PRUN.PID = 3) then // derecha disara hacia la izquierda
     begin
       B.x   := PRUN.x - 15 - 2;
       B.y   := PRUN.y + (PRUN.Alto div 2);
       B.Dir := 2;
       B.Ancho := 15; B.Alto := 6;
     end;

     Q.Meter(B);
  end;
end;

procedure TForm1.FinDelJuego(Mensaje: String);
begin
  Estado := 1;
  ShowMessage(Mensaje);
end;

procedure TForm1.Dibujar(P: PCB);
begin
  Rectangulo(P.x, P.y, P.Ancho, P.Alto, P.Color);
end;

procedure TForm1.Borrar(P: PCB);
begin
  Rectangulo(P.x, P.y, P.Ancho, P.Alto, Color);
end;

procedure TForm1.Rectangulo(x, y, Ancho, Alto, Color: Integer);
begin
  Canvas.Pen.Color := Color;
  Canvas.Brush.Color := Color;
  Canvas.Rectangle(x, y, x+Ancho, y+Alto);
end;

function TForm1.MaxX: Integer;
begin
  RESULT := ClientWidth;
end;

function TForm1.MaxY: Integer;
begin
  RESULT := ClientHeight;
end;

end.
