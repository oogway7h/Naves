unit uFrmMain;

interface

uses
  uCola,
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Menus, ExtCtrls, MMSystem;


const
  ST_MENU      = 3;
  ST_JUGANDO   = 0;
  ST_GANO      = 1;
  ST_PERDIO    = 2;
  ST_SELECCION = 4;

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

    procedure FormDestroy(Sender: TObject);
    procedure FormMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormPaint(Sender: TObject);

    procedure FormActivate(Sender: TObject);

  private
    User        : PCB;
    Q           : Cola;
    Estado      : Integer;

    bmpMenu     : TBitmap;
    bmpJugador  : TBitmap;
    bmpEnemigo  : TBitmap;
    bmpBalaU    : TBitmap;
    bmpBalaE    : TBitmap;
    bmpFondo    : TBitmap;


    bmpOpcion1  : TBitmap;
    bmpOpcion2  : TBitmap;

    BalasActivas: Integer;
    NavesVivas  : Integer;
    PosEnemigos : Array[1..3] of PCB;

    BotonJugar  : TRect;
    BotonNaves  : TRect;

    RectNave1   : TRect;
    RectNave2   : TRect;
    BotonVolver : TRect;

    procedure InitJuego();
    procedure cicloJuego;
    procedure Planificador;

    procedure moverNave(PRUN:PCB);
    procedure moverBalaU(PRUN:PCB);
    procedure moverBalaN(PRUN:PCB);

    procedure Dibujar(P:PCB);
    procedure Borrar(P:PCB);
    procedure Rectangulo(x,y, Ancho, Alto, Color : Integer);

    procedure CargarImagenes;
    procedure DibujarMenu;
    procedure DibujarSeleccion;

    function MaxX : Integer;
    function MaxY : Integer;
    function HayColision(A, B: PCB): Boolean;
    procedure FinDelJuego(Mensaje: String);
    procedure reproducirMusica();
    procedure sonidoDisparo();
    procedure explosion();
  public

  end;

var
  Form1: TForm1;

implementation
{$R *.dfm}

procedure TForm1.CargarImagenes;
begin
  bmpMenu:= TBitmap.Create;
  bmpJugador:= TBitmap.Create;
  bmpEnemigo:= TBitmap.Create;
  bmpBalaU:= TBitmap.Create;
  bmpBalaE:= TBitmap.Create;
  bmpFondo:= TBitmap.Create;

  bmpOpcion1 := TBitmap.Create;
  bmpOpcion2 := TBitmap.Create;

  try

    if FileExists('assets/menu.bmp') then bmpMenu.LoadFromFile('assets/menu.bmp');

    if FileExists('assets/nave1.bmp') then bmpOpcion1.LoadFromFile('assets/nave1.bmp')
    else if FileExists('assets/jugador.bmp') then bmpOpcion1.LoadFromFile('assets/jugador.bmp');

    if FileExists('assets/nave2.bmp') then bmpOpcion2.LoadFromFile('assets/nave2.bmp')
    else if FileExists('assets/jugador.bmp') then bmpOpcion2.LoadFromFile('assets/jugador.bmp');


    if FileExists('assets/jugador.bmp') then bmpJugador.LoadFromFile('assets/jugador.bmp');

    if FileExists('assets/enemigo.bmp') then bmpEnemigo.LoadFromFile('assets/enemigo.bmp');
    if FileExists('assets/bala_user.bmp') then bmpBalaU.LoadFromFile('assets/bala_user.bmp');
    if FileExists('assets/bala_enemy.bmp') then bmpBalaE.LoadFromFile('assets/bala_enemy.bmp');
    if FileExists('assets/fondo_juego.bmp') then bmpFondo.LoadFromFile('assets/fondo_juego.bmp');

    bmpJugador.Transparent := True;
    bmpJugador.TransparentColor := clFuchsia;

    bmpOpcion1.Transparent := True; bmpOpcion1.TransparentColor := clFuchsia;
    bmpOpcion2.Transparent := True; bmpOpcion2.TransparentColor := clFuchsia;

    bmpEnemigo.Transparent := True;
    bmpEnemigo.TransparentColor := clFuchsia;

    bmpBalaU.Transparent := True;
    bmpBalaU.TransparentColor := clFuchsia;

    bmpBalaE.Transparent := True;
    bmpBalaE.TransparentColor := clFuchsia;

  except
    ShowMessage('No se encontraron algunas imagenes');
  end;
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  Q := Cola.Create;
  Randomize;
  DoubleBuffered := True;
  reproducirMusica();
  CargarImagenes;
  Estado := ST_MENU;
  // DibujarMenu se llama en Activate o Paint
end;


procedure TForm1.FormActivate(Sender: TObject);
begin
  if Estado = ST_MENU then DibujarMenu();
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  bmpMenu.Free;
  bmpJugador.Free;
  bmpEnemigo.Free;
  bmpBalaU.Free;
  bmpBalaE.Free;
  bmpFondo.Free;
  bmpOpcion1.Free;
  bmpOpcion2.Free;
  Q.Free;
  PlaySound(nil,0,0);
end;

procedure TForm1.FormPaint(Sender: TObject);
begin
  if Estado = ST_MENU then DibujarMenu();
  if Estado = ST_SELECCION then DibujarSeleccion();
end;

procedure TForm1.FormMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if Estado = ST_MENU then
  begin

    if PtInRect(BotonNaves, Point(X, Y)) then
    begin
        Estado := ST_SELECCION;
        DibujarSeleccion();
        Exit;
    end;

    InitJuego();
    cicloJuego();
  end
  else if Estado = ST_SELECCION then
  begin
      if PtInRect(RectNave1, Point(X, Y)) then
      begin
          bmpJugador.Assign(bmpOpcion1);
          bmpJugador.Transparent := True; bmpJugador.TransparentColor := clFuchsia;
          Estado := ST_MENU;
          DibujarMenu();
          //ShowMessage('Nave 1 Seleccionada');
      end
      else if PtInRect(RectNave2, Point(X, Y)) then
      begin
          bmpJugador.Assign(bmpOpcion2); // Copia la imagen 2 al jugador
          bmpJugador.Transparent := True; bmpJugador.TransparentColor := clFuchsia;
          Estado := ST_MENU;
          DibujarMenu();
          //ShowMessage('Nave 2 Seleccionada');
      end
      else if PtInRect(BotonVolver, Point(X, Y)) then
      begin
          Estado := ST_MENU;
          DibujarMenu();
      end;
  end;
end;

procedure TForm1.DibujarMenu;
var
  Texto: String;
  AnchoTexto, AltoTexto, XTexto, YTexto: Integer;
begin

  if (bmpMenu <> nil) and (not bmpMenu.Empty) then
     Canvas.StretchDraw(ClientRect, bmpMenu)
  else
  begin
     Canvas.Brush.Color := clNavy;
     Canvas.FillRect(ClientRect);
  end;

  BotonJugar := Rect((MaxX div 2) - 80, (MaxY div 2), (MaxX div 2) + 80, (MaxY div 2) + 40);
  Canvas.Pen.Color := clWhite;
  Canvas.Brush.Color := clGray;
  Canvas.Rectangle(BotonJugar);

  Texto := 'JUGAR';
  Canvas.Font.Size := 14;
  Canvas.Font.Color := clWhite; Canvas.Font.Style := [fsBold];
  AnchoTexto := Canvas.TextWidth(Texto);
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(BotonJugar.Left + ((BotonJugar.Right - BotonJugar.Left) div 2) - (AnchoTexto div 2), BotonJugar.Top + 10, Texto);


  //boton para cambiar Nave
  BotonNaves := Rect((MaxX div 2) - 80, (MaxY div 2) + 60, (MaxX div 2) + 80, (MaxY div 2) + 100);
  Canvas.Brush.Color := clMaroon;
  Canvas.Brush.Style := bsSolid;
  Canvas.Rectangle(BotonNaves);

  Texto := 'CAMBIAR NAVE';
  Canvas.Font.Size := 10;
  AnchoTexto := Canvas.TextWidth(Texto);
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(BotonNaves.Left + ((BotonNaves.Right - BotonNaves.Left) div 2) - (AnchoTexto div 2), BotonNaves.Top + 12, Texto);

  // Titulo
  Canvas.Font.Size := 24;
  Texto := 'Space Wars';
  AnchoTexto := Canvas.TextWidth(Texto);
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut((MaxX div 2) - (AnchoTexto div 2), 50, Texto);
end;

procedure TForm1.DibujarSeleccion;
var
  Texto: String;
begin
  Canvas.Brush.Color := clBlack;
  Canvas.FillRect(ClientRect);

  Canvas.Font.Name := 'Arial'; Canvas.Font.Size := 20; Canvas.Font.Color := clWhite;
  Texto := 'SELECCIONA TU NAVE';
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut((MaxX div 2) - (Canvas.TextWidth(Texto) div 2), 30, Texto);

  // Areas de las naves
  RectNave1 := Rect((MaxX div 4) - 50, (MaxY div 2) - 50, (MaxX div 4) + 50, (MaxY div 2) + 50);
  RectNave2 := Rect((MaxX * 3 div 4) - 50, (MaxY div 2) - 50, (MaxX * 3 div 4) + 50, (MaxY div 2) + 50);

  // Dibujar Nave 1
  Canvas.Brush.Style := bsSolid; Canvas.Brush.Color := clGray;
  Canvas.Rectangle(RectNave1);
  if not bmpOpcion1.Empty then Canvas.StretchDraw(RectNave1, bmpOpcion1);
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(RectNave1.Left, RectNave1.Bottom + 10, 'Opcion 1');

  // Dibujar Nave 2
  Canvas.Brush.Style := bsSolid; Canvas.Brush.Color := clGray;
  Canvas.Rectangle(RectNave2);
  if not bmpOpcion2.Empty then Canvas.StretchDraw(RectNave2, bmpOpcion2);
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(RectNave2.Left, RectNave2.Bottom + 10, 'Opcion 2');

  // Boton Volver
  BotonVolver := Rect(20, MaxY - 60, 120, MaxY - 20);
  Canvas.Brush.Style := bsSolid; Canvas.Brush.Color := clRed;
  Canvas.Rectangle(BotonVolver);
  Canvas.Font.Size := 10;
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(BotonVolver.Left + 20, BotonVolver.Top + 10, 'VOLVER');
end;

procedure TForm1.explosion;
begin
  if FileExists('assets/explosion.wav')then
  PlaySound('assets/explosion.wav',0,SND_ASYNC);
end;

procedure TForm1.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  B,B2,B3 : PCB;
begin
  if Estado <> ST_JUGANDO then Exit;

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
       if User.x > MaxX - User.Ancho then User.x := MaxX - User.Ancho;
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
      sonidoDisparo();
       if BalasActivas <= 6 then
       begin
         B.Tipo:= BALAU;
         B.Color:= clYellow;
         B.ancho:= 5;
         B.Alto:= 15;
         B.y:= user.y - B.alto;
         B.x:= user.x + (user.Ancho div 2);
         B.Hora:= GetTickCount;
         B.Retardo := 20;
         B.Dir:=1;
         Dibujar(B);
         Q.Meter(B);

         // Bala 2 izquierda
         B2.Tipo:=BALAU;
         B2.Color:=clRed;
         B2.Ancho:=15;
         B2.Alto:=5;
         B2.x:=user.x;
         B2.y:=user.y-10;
         B2.Hora:=GetTickCount;
         B2.Retardo:=20;
         B2.Dir:=0;
         Dibujar(B2);
         Q.Meter(B2);

         // Bala 3 derecha
         B3.Tipo:=BALAU;
         B3.Color:=clRed;
         B3.Ancho:=15;
         B3.Alto:=5;
         B3.x:=user.x+user.Ancho;
         B3.y:=user.y-10;
         B3.Hora:=GetTickCount;
         B3.Retardo:=20;
         B3.Dir:=2;
         Dibujar(B3);
         Q.Meter(B3);

         BalasActivas := BalasActivas + 3;
       end;
    End;


    VK_ESCAPE: Begin
       Estado := ST_MENU;
       DibujarMenu;
    End;
  end;
end;

procedure TForm1.InitJuego;
var
  i: Integer;
begin
  Q.Init;
  if (bmpFondo <> nil) and (not bmpFondo.Empty) then
     Canvas.StretchDraw(ClientRect, bmpFondo)
  else
  begin
     Canvas.Brush.Color := clBlack;
     Canvas.FillRect(ClientRect);
  end;

  Estado := ST_JUGANDO;
  BalasActivas := 0;
  NavesVivas := 3;


  user.Tipo:= -1;
  user.Ancho:= 40;
  user.Alto:= 40;
  user.Color:= clLime;
  user.x := (MaxX div 2) - 20;
  user.y := MaxY - user.Alto - 10;
  Dibujar(user);

  // Izquierda
  PosEnemigos[1].PID:= 1;
  PosEnemigos[1].Tipo:= NAVE;
  PosEnemigos[1].Ancho:= 40;
  PosEnemigos[1].Alto:= 40;
  PosEnemigos[1].Color:= clRed;
  PosEnemigos[1].x:= 10;
  PosEnemigos[1].y:= MaxY div 2;
  PosEnemigos[1].Hora:= GetTickCount();
  PosEnemigos[1].Retardo:= 30;
  PosEnemigos[1].Dir:= 2; //2=Arriba, 3=Abajo
  Q.Meter(PosEnemigos[1]);

  // centro arriba
  PosEnemigos[2].PID:= 2;
  PosEnemigos[2].Tipo:= NAVE;
  PosEnemigos[2].Ancho:= 40;
  PosEnemigos[2].Alto:= 40;
  PosEnemigos[2].Color:= clFuchsia;
  PosEnemigos[2].x:= (MaxX div 2) - 20;
  PosEnemigos[2].y:= 10;
  PosEnemigos[2].Hora:= GetTickCount();
  PosEnemigos[2].Retardo:= 40;
  PosEnemigos[2].Dir:= 0; // 0=Derecha, 1=Izquierda
  Q.Meter(PosEnemigos[2]);

  // Derecha
  PosEnemigos[3].PID:= 3;
  PosEnemigos[3].Tipo:= NAVE;
  PosEnemigos[3].Ancho:= 40;
  PosEnemigos[3].Alto:= 40;
  PosEnemigos[3].Color:= clRed;
  PosEnemigos[3].x:= MaxX - 50;
  PosEnemigos[3].y:= MaxY div 2;
  PosEnemigos[3].Hora:= GetTickCount();
  PosEnemigos[3].Retardo:= 30;
  PosEnemigos[3].Dir:= 3; // Empieza bajando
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

procedure TForm1.sonidoDisparo;
begin
     if FileExists('assets/disparo.wav') then
     PlaySound('assets/disparo.wav', 0, SND_ASYNC);
end;

procedure TForm1.cicloJuego;
begin
  while (Estado = ST_JUGANDO) do
  begin
    Application.ProcessMessages();
    Planificador();
    Sleep(1);
  end;

  if Estado <> ST_JUGANDO then
  begin
     Sleep(1500);
     Estado := ST_MENU;
     DibujarMenu;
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
    explosion();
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

  if PRUN.Dir = 1 then  // para que las balas de los lados salgan en diagonal borrar el if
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
       explosion();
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

  //nave del centro
  if (PRUN.PID = 2) then
  begin
    if PRUN.Dir = 0 then PRUN.x := PRUN.x + 5 else PRUN.x := PRUN.x - 5;
    if PRUN.x >= (MaxX - PRUN.Ancho) then PRUN.Dir := 1;
    if PRUN.x <= 0 then PRUN.Dir := 0;
  end;

  //nave de la izquierda
  if (PRUN.PID = 1) then
  begin
    if PRUN.Dir = 2 then PRUN.y := PRUN.y - 5 else PRUN.y := PRUN.y + 5; // 2=Arriba, 3=Abajo
    if PRUN.y <= 0 then PRUN.Dir := 3;
    if PRUN.y >= (MaxY -PRUN.Ancho) then PRUN.Dir := 2;
  end;

  //nave derecha
  if (PRUN.PID = 3) then
  begin
    if PRUN.Dir = 2 then PRUN.y := PRUN.y - 5 else PRUN.y := PRUN.y + 5;
    if PRUN.y <= 0 then PRUN.Dir := 3;
    if PRUN.y >= (MaxY-PRUN.Ancho) then PRUN.Dir := 2;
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
        B.x:= PRUN.x + PRUN.Ancho + 2;
        B.y:= PRUN.y + (PRUN.Alto div 2);
        B.Dir:= 0;
        B.Ancho:= 15; B.Alto := 6;
      end;

      if (PRUN.PID = 2) then // centro dispara hacia abajo
      begin
        B.x:= PRUN.x + (PRUN.Ancho div 2);
        B.y:= PRUN.y + PRUN.Alto + 2;
        B.Dir:= 1;
        B.Ancho:= 6; B.Alto := 15;
      end;

      if (PRUN.PID = 3) then // derecha disara hacia la izquierda
      begin
        B.x:= PRUN.x - 15 - 2;
        B.y:= PRUN.y + (PRUN.Alto div 2);
        B.Dir:= 2;
        B.Ancho:= 15; B.Alto := 6;
      end;

      Q.Meter(B);
  end;
end;

procedure TForm1.FinDelJuego(Mensaje: String);
begin
  Estado := ST_GANO;
  ShowMessage(Mensaje);
end;

procedure TForm1.Dibujar(P: PCB);
begin

  if P.Tipo = -1 then //usuario
  begin
     if bmpJugador.Empty = False then
        Canvas.StretchDraw(Rect(P.x, P.y, P.x + P.Ancho+15, P.y + P.Alto+15), bmpJugador)
     else
        Rectangulo(P.x, P.y, P.Ancho, P.Alto, clLime);
  end
  else if P.Tipo = NAVE then // enemigo
  begin
     if bmpEnemigo.Empty = False then
        Canvas.StretchDraw(Rect(P.x, P.y, P.x + P.Ancho+15, P.y + P.Alto+15), bmpEnemigo)
     else
        Rectangulo(P.x, P.y, P.Ancho, P.Alto, clRed);
  end
  else if P.Tipo = BALAU then //bala usuario
  begin
     if bmpBalaU.Empty = False then
        Canvas.StretchDraw(Rect(P.x, P.y, P.x + P.Ancho+15, P.y + P.Alto+15), bmpBalaU)
     else
        Rectangulo(P.x, P.y, P.Ancho, P.Alto, clYellow);
  end
  else if P.Tipo = BALAN then //bala enemigo
  begin
     if bmpBalaE.Empty = False then
        Canvas.StretchDraw(Rect(P.x, P.y, P.x + P.Ancho+15, P.y + P.Alto+15), bmpBalaE)
     else
        Rectangulo(P.x, P.y, P.Ancho, P.Alto, clWhite);
  end;
end;

procedure TForm1.Borrar(P: PCB);
var
  DestRect, SourceRect: TRect;
begin
  //el rectangulo que se va a limpiar
  DestRect := Rect(P.x, P.y, P.x + P.Ancho + 15, P.y + P.Alto + 15);

  if (bmpFondo <> nil) and (not bmpFondo.Empty) then
  begin
    //calcular el pedazo de la imagen de fondo para esa posivion
    SourceRect.Left:= DestRect.Left   * bmpFondo.Width  div ClientWidth;
    SourceRect.Top:= DestRect.Top    * bmpFondo.Height div ClientHeight;
    SourceRect.Right:= DestRect.Right  * bmpFondo.Width  div ClientWidth;
    SourceRect.Bottom:= DestRect.Bottom * bmpFondo.Height div ClientHeight;

    //copia ese pedazo del fondo al canvas
    Canvas.CopyRect(DestRect, bmpFondo.Canvas, SourceRect);
  end
  else
  begin
    Rectangulo(P.x, P.y, P.Ancho+15, P.Alto+15, clBlack);
  end;
end;
procedure TForm1.Rectangulo(x, y, Ancho, Alto, Color: Integer);
begin
  Canvas.Pen.Color := Color;
  Canvas.Brush.Color := Color;
  Canvas.Rectangle(x, y, x+Ancho, y+Alto);
end;

procedure TForm1.reproducirMusica;
begin

  if FileExists('assets/musica.wav')then
  begin
     PlaySound('assets/musica.wav',0,SND_ASYNC or SND_LOOP);
  end;
end;


function TForm1.MaxX: Integer;
begin
  RESULT := ClientWidth;
end;

function TForm1.MaxY: Integer;
begin
  RESULT:= ClientHeight;
end;

end.
