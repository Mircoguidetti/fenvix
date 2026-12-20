// Percorso dei dati della corsia "a gruppo" (passo 2 di docs/rtl-fpga/corsia-calendario/registri/PIANO.md, 19/12/2026).
// Prova, non il core vero: S posti che emettono un'istruzione per ciclo, registri della corsia in banchi per chi
// scrive, inoltro, ALU con le operazioni della corsia di contratti/isa.csv (non LLD/LST), uscite per SEND/XSEND.
//
// Indirizzi da 12 bit (4.096 registri, deciso da Mirco il 19/12): banco = indirizzo[11:8], 256 registri per banco.
//   banchi 0 .. A-1: arrivi (porta d'arrivo j scrive solo nel banco j; indirizzi < 2.048, raggiungibili dal SEND
//   dei core normali, rd da 11 bit); banchi 8 .. 8+S-1: posti (il posto s scrive solo nel banco 8+s).
// Letture: porta (posto s, campo k), k = a b c d. NCOP copie per banco:
//   NCOP = 4  -> copia k: il campo k di tutti i posti legge la copia k (vincolo: per banco e campo, al più un
//                indirizzo diverso per ciclo fra i posti);
//   NCOP = 2  -> copia k % 2 (a, c sulla 0; b, d sulla 1);
//   NCOP = 32 -> una copia per porta (replica piena, nessun vincolo; solo con S = 8).
//   Indirizzo di una copia = OR degli indirizzi delle porte del suo gruppo che leggono un registro in quel banco,
//   solo dei campi che per quel codice sono registri (maschera da isa.csv).
// Tempi: istruzione al ciclo t (ingressi registrati dalla memoria di programma, fuori di qui); scrittura nel banco
//   alla fine del ciclo t+Lf; un SEND/XSEND esce alla fine del ciclo t+Lf come una scrittura (ISA §4, calendario:
//   arrivo a t + Lf + h), con C = 0. Un arrivo scritto alla fine del ciclo X si legge dal banco dal ciclo X+1, senza
//   inoltro. Host: con host_we scrive in tutte le copie del banco al posto della porta normale (fra due Vcycle).
//   Lf 2 (e 3): OR degli indirizzi, lettura dei banchi senza clock (LUTRAM), scelta del banco e inoltro nel ciclo t,
//     operandi in registro alla fine di t; ALU al ciclo t+1; Lf-1 registri dopo l'ALU. Chi legge al ciclo t+Lf
//     prende il valore dall'inoltro (ultimo stadio del posto che scrive quel banco); da t+Lf+1 dal banco.
//   Lf 4 (piano, passo 2: uno stadio in più prima e uno dopo l'ALU): OR degli indirizzi e lettura della LUTRAM nel
//     ciclo t, uscite dei banchi in registro; scelta del banco e inoltro al ciclo t+1; ALU al ciclo t+2; 2 registri
//     dopo l'ALU. Chi legge al ciclo e un valore scritto da un'istruzione del ciclo e-Lf (scritto alla fine di e, dopo
//     la lettura della LUTRAM) lo prende al ciclo e+1 dal registro delle scritture (wv/wa/wd).
module corsia #(parameter S = 8, A = 8, NCOP = 4, LF = 2) (
  input clk,
  input [S-1:0] v,                      // posto s emette
  input [S*5-1:0] op,                   // codice operativo (bit 63-59 della ISA; LUT = 30)
  input [S*12-1:0] rd, fa, fb, fc, fd,  // campi da 12 bit (registri o costanti, come ISA §7)
  input [S*5-1:0] ff,                   // voce della tabella di LUT
  input [A-1:0] av, input [A*8-1:0] aa, input [A*17-1:0] ad,   // arrivi: porta j -> banco j, indirizzo locale
  input host_we, input [11:0] host_a, input [16:0] host_d,     // host (fra due Vcycle)
  input lut_we, input [4:0] lut_a, input [15:0] lut_d,          // tabella delle funzioni (al caricamento)
  output reg [S-1:0] wv, output reg [S*12-1:0] wa, output reg [S*17-1:0] wd,   // scritture dei posti (per le prove)
  output reg [S-1:0] sv, output reg [S*17-1:0] sd, output reg [S*12-1:0] sdst  // SEND / XSEND in uscita
);
  localparam NB = 16, PB = 8;           // banchi; primo banco dei posti
  localparam NP = S * 4;                // porte di lettura
  localparam PRE = (LF >= 4) ? 1 : 0;   // stadio in più prima dell'ALU
  localparam K = LF - 1 - PRE;          // stadi dopo l'ALU; l'ultimo (K) scrive nel banco
  // ---------------- maschera dei campi registro e "scrive rd" per codice (isa.csv)
  function [3:0] maschera(input [4:0] o);
    case (o)
      5'd2, 5'd4, 5'd7, 5'd8, 5'd9, 5'd10, 5'd11, 5'd17, 5'd18, 5'd19: maschera = 4'b0011;  // a b
      5'd3, 5'd5, 5'd20: maschera = 4'b0111;                                                 // a b c
      5'd6, 5'd12, 5'd13, 5'd14, 5'd16, 5'd23, 5'd24: maschera = 4'b0001;                    // a
      5'd15: maschera = 4'b0011;                                                             // FSHR a b (#k in c)
      5'd30: maschera = 4'b1111;                                                             // LUT a b c d
      default: maschera = 4'b0000;                                                           // NOP, SET
    endcase
  endfunction
  function scrive(input [4:0] o);
    scrive = !(o == 5'd0 || o == 5'd23 || o == 5'd24 || o == 5'd21 || o == 5'd22);
  endfunction
  // ---------------- porte di lettura
  wire [11:0] pa [0:NP-1];
  wire        pm [0:NP-1];
  genvar s, b, c;
  generate for (s = 0; s < S; s = s + 1) begin : gp
    wire [3:0] m = v[s] ? maschera(op[s*5 +: 5]) : 4'b0;
    assign pa[s*4+0] = fa[s*12 +: 12]; assign pm[s*4+0] = m[0];
    assign pa[s*4+1] = fb[s*12 +: 12]; assign pm[s*4+1] = m[1];
    assign pa[s*4+2] = fc[s*12 +: 12]; assign pm[s*4+2] = m[2];
    assign pa[s*4+3] = fd[s*12 +: 12]; assign pm[s*4+3] = m[3];
  end endgenerate
  function integer gruppo(input integer p);
    gruppo = (NCOP == 4) ? p % 4 : (NCOP == 2) ? p % 2 : p;
  endfunction
  // ---------------- scritture nei banchi (una porta per banco; host al suo posto)
  wire        bw  [0:NB-1];
  wire [7:0]  bwa [0:NB-1];
  wire [16:0] bwd [0:NB-1];
  reg  [S-1:0]   pv  [1:K];            // pipeline dopo l'ALU: valido e scrive, indirizzo, risultato (stadi 1 .. K)
  reg  [S*12-1:0] prd [1:K];
  reg  [S*17-1:0] pr  [1:K];
  reg  [S-1:0]   ps  [1:K];             // SEND / XSEND e destinazione, stessi stadi
  reg  [S*12-1:0] pds [1:K];
  generate for (b = 0; b < NB; b = b + 1) begin : gw
    if (b < A) begin : arr
      assign bw[b]  = host_we ? (host_a[11:8] == b) : av[b];
      assign bwa[b] = host_we ? host_a[7:0] : aa[b*8 +: 8];
      assign bwd[b] = host_we ? host_d : ad[b*17 +: 17];
    end else if (b >= PB && b < PB + S) begin : pos
      assign bw[b]  = host_we ? (host_a[11:8] == b) : pv[K][b-PB];
      assign bwa[b] = host_we ? host_a[7:0] : prd[K][(b-PB)*12 +: 8];
      assign bwd[b] = host_we ? host_d : pr[K][(b-PB)*17 +: 17];
    end else begin : vuoto
      assign bw[b] = 1'b0; assign bwa[b] = 8'd0; assign bwd[b] = 17'd0;
    end
  end endgenerate
  // ---------------- banchi: NCOP copie, lettura senza clock
  wire [16:0] q [0:NB-1][0:NCOP-1];     // uscita della copia nel ciclo della lettura
  wire [16:0] qr [0:NB-1][0:NCOP-1];    // la stessa al ciclo dopo (solo con PRE)
  generate for (b = 0; b < NB; b = b + 1) begin : gb
    if (b >= A && !(b >= PB && b < PB + S)) begin : nessuno      // banco senza scrittore: non c'è
      for (c = 0; c < NCOP; c = c + 1) begin : gz
        assign q[b][c] = 17'd0; assign qr[b][c] = 17'd0;
      end
    end else begin : scritto
     for (c = 0; c < NCOP; c = c + 1) begin : gc
      reg [7:0] ind;
      integer p;
      always @* begin
        ind = 8'd0;
        for (p = 0; p < NP; p = p + 1)
          if (gruppo(p) == c && pm[p] && pa[p][11:8] == b) ind = ind | pa[p][7:0];
      end
      (* ram_style = "distributed" *) reg [16:0] mem [0:255];
      always @(posedge clk) if (bw[b]) mem[bwa[b]] <= bwd[b];
      assign q[b][c] = mem[ind];
      if (PRE) begin : rq
        reg [16:0] r;
        always @(posedge clk) r <= mem[ind];
        assign qr[b][c] = r;
      end else begin : nq
        assign qr[b][c] = 17'd0;
      end
     end
    end
  end endgenerate
  // ---------------- operandi: banco dell'indirizzo, inoltro dal posto che scrive quel banco
  reg [16:0] opnd [0:NP-1];
  reg [11:0] par [0:NP-1];              // indirizzo della porta al ciclo dopo (solo con PRE)
  integer p2;
  always @(posedge clk)
    for (p2 = 0; p2 < NP; p2 = p2 + 1) begin : op_reg
      reg [3:0] bb; reg [16:0] x; integer w;
      if (PRE) begin                           // ciclo t+1: banco e inoltro dal registro delle scritture
        bb = par[p2][11:8];
        x = qr[bb][gruppo(p2)];
        for (w = 0; w < S; w = w + 1)          // indici costanti: niente moltiplicatori per gli indici
          if (bb == PB + w && wv[w] && wa[w*12 +: 12] == par[p2]) x = wd[w*17 +: 17];
      end else begin                           // ciclo t: banco e inoltro dall'ultimo stadio
        bb = pa[p2][11:8];
        x = q[bb][gruppo(p2)];
        for (w = 0; w < S; w = w + 1)
          if (bb == PB + w && pv[K][w] && prd[K][w*12 +: 12] == pa[p2]) x = pr[K][w*17 +: 17];
      end
      opnd[p2] <= x;
      par[p2] <= pa[p2];
    end
  // ---------------- ALU (ciclo t+1, con PRE t+2)
  reg [4:0]  op1 [0:S-1]; reg [11:0] rd1 [0:S-1]; reg [11:0] b1 [0:S-1]; reg [11:0] c1 [0:S-1];
  reg [4:0]  f1 [0:S-1]; reg v1 [0:S-1]; reg [11:0] a1 [0:S-1];
  reg [4:0]  op0 [0:S-1]; reg [11:0] rd0 [0:S-1]; reg [11:0] b0 [0:S-1]; reg [11:0] c0 [0:S-1];   // solo con PRE
  reg [4:0]  f0 [0:S-1]; reg v0 [0:S-1]; reg [11:0] a0 [0:S-1];
  reg [15:0] tab [0:31];
  always @(posedge clk) if (lut_we) tab[lut_a] <= lut_d;
  integer i;
  always @(posedge clk)
    for (i = 0; i < S; i = i + 1) begin
      op0[i] <= op[i*5 +: 5]; rd0[i] <= rd[i*12 +: 12]; a0[i] <= fa[i*12 +: 12]; b0[i] <= fb[i*12 +: 12];
      c0[i] <= fc[i*12 +: 12]; f0[i] <= ff[i*5 +: 5]; v0[i] <= v[i];
      if (PRE) begin
        op1[i] <= op0[i]; rd1[i] <= rd0[i]; a1[i] <= a0[i]; b1[i] <= b0[i]; c1[i] <= c0[i]; f1[i] <= f0[i]; v1[i] <= v0[i];
      end else begin
        op1[i] <= op[i*5 +: 5]; rd1[i] <= rd[i*12 +: 12]; a1[i] <= fa[i*12 +: 12]; b1[i] <= fb[i*12 +: 12];
        c1[i] <= fc[i*12 +: 12]; f1[i] <= ff[i*5 +: 5]; v1[i] <= v[i];
      end
    end
  reg [16:0] res [0:S-1];
  always @* begin : alu
    integer j, n; reg [15:0] x, y; reg [16:0] z, cc; reg [31:0] pr32; reg [15:0] t16;
    for (j = 0; j < S; j = j + 1) begin
      x = opnd[j*4+0][15:0]; y = opnd[j*4+1][15:0]; cc = opnd[j*4+2]; z = 17'd0; pr32 = x * y; t16 = 16'd0;
      case (op1[j])
        5'd1:  z = {1'b0, a1[j][7:0], b1[j][7:0]};                         // SET (#v nei campi a, b)
        5'd2:  z = {1'b0, x} + {1'b0, y};                                  // ADD: C = riporto
        5'd3:  z = {1'b0, x} + {1'b0, y} + cc[16];                         // ADDC
        5'd4:  z = {x < y, x - y};                                         // SUB: C = 1 se a < b
        5'd5:  z = {{1'b0, x} < ({1'b0, y} + cc[16]), x - y - cc[16]};     // SUBB
        5'd6:  z = {16'd0, opnd[j*4+0][16]};                               // GETC
        5'd7:  z = {1'b0, pr32[15:0]};                                 // MUL e MULH: un moltiplicatore
        5'd8:  z = {1'b0, pr32[31:16]};
        5'd9:  z = {1'b0, x & y};
        5'd10: z = {1'b0, x | y};
        5'd11: z = {1'b0, x ^ y};
        5'd12: z = {1'b0, x << b1[j][3:0]};
        5'd13: z = {1'b0, x >> b1[j][3:0]};
        5'd14: z = {1'b0, $signed(x) >>> b1[j][3:0]};
        5'd15: z = {1'b0, 16'hFFFF & ({y, x} >> c1[j][3:0])};             // FSHR (#k nel campo c)
        5'd16: begin t16 = x >> b1[j][3:0]; z = {1'b0, t16 & (c1[j][4] ? 16'hFFFF : (16'd1 << c1[j][3:0]) - 16'd1)}; end  // SLICE
        5'd17: z = {16'd0, x == y};
        5'd18: z = {16'd0, x < y};
        5'd19: z = {16'd0, $signed(x) < $signed(y)};
        5'd20: z = {1'b0, cc[0] ? x : y};                                 // MUX
        5'd30: for (n = 0; n < 16; n = n + 1)                             // LUT
                 z[n] = tab[f1[j]][{opnd[j*4+3][n], cc[n], y[n], x[n]}];
        5'd23, 5'd24: z = opnd[j*4+0];                                    // SEND / XSEND: il valore di a
        default: z = 17'd0;
      endcase
      res[j] = z;
    end
  end
  // ---------------- dopo l'ALU: K stadi; l'ultimo scrive nel banco, fa l'inoltro e manda i SEND
  integer g, e;
  always @(posedge clk) begin
    for (g = 0; g < S; g = g + 1) begin
      pv[1][g] <= v1[g] && scrive(op1[g]);
      prd[1][g*12 +: 12] <= rd1[g];
      pr[1][g*17 +: 17] <= res[g];
      ps[1][g] <= v1[g] && (op1[g] == 5'd23 || op1[g] == 5'd24);
      pds[1][g*12 +: 12] <= b1[g];
    end
    for (e = 2; e <= K; e = e + 1) begin
      pv[e] <= pv[e-1]; prd[e] <= prd[e-1]; pr[e] <= pr[e-1]; ps[e] <= ps[e-1]; pds[e] <= pds[e-1];
    end
    wv <= pv[K]; wa <= prd[K]; wd <= pr[K];
    sv <= ps[K]; sdst <= pds[K];
    for (g = 0; g < S; g = g + 1) sd[g*17 +: 17] <= {1'b0, pr[K][g*17 +: 16]};   // all'arrivo C = 0 (ISA §4)
  end
endmodule
