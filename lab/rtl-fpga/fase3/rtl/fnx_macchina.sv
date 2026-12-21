// Macchina di una FPGA: NX × NY core su un toro 2D, contatore del Vcycle, porta dell'host (N1).
// ISA v2 (docs/rtl-fpga/contratti/ISA.md); fase 3 P3 e P6 (docs/rtl-fpga/fase3/PROGETTO-fase3.md).
//
// Vcycle: l'host scrive 1 nel registro `avvio` a motore fermo; la macchina fa NPREP cicli di preparazione (ogni core
// riempie la coda del programma e mette la prima istruzione in testa), poi i cicli 0 .. VCPL-1 (ISA §2), poi si
// ferma. Tutti gli effetti di un programma valido arrivano entro il ciclo VCPL (ISA §2 punto 3): a motore fermo nella
// pipeline e nella rete non resta niente.
//
// Porta dell'host (una per FPGA). Richiesta al ciclo q (h_req con h_we, h_addr, h_wd); risposta al ciclo q+1
// (h_ack, h_rd). Indirizzi:
//   h_addr[31] = 0: un core. [30:20] numero del core (y * NX + x), [19:18] spazio, [17:0] posto nello spazio
//                  (spazi in fnx_core.sv). Solo a motore fermo: a motore in corsa il comando non fa niente e accende
//                  il bit 0 degli errori.
//   h_addr[31] = 1: registri della macchina, [3:0]: 0 VCPL (lettura e scrittura), 1 avvio (scrittura), 2 stato
//                  (lettura: 0 fermo, 1 preparazione, 2 corsa), 3 errori (lettura; scrivendo, i bit a 1 si spengono),
//                  4 ciclo nel Vcycle, 5 Vcycle fatti. Le scritture a motore in corsa non fanno niente e accendono il
//                  bit 0 degli errori; le letture vanno sempre.
// Errori (si tengono finché l'host non li spegne): bit 0 comando dell'host a motore in corsa; bit 1 due messaggi su
// un collegamento x; bit 2 su un collegamento y; bit 3 due arrivi nello stesso core; bit 4 coda del programma vuota.
module fnx_macchina #(
  parameter int NX = 3, parameter int NY = 3,
  parameter int L = 14,
  parameter int W = 16384,
  parameter logic [2047:0] MEM_MASK = '1,   // bit n = 1: il core n ha la memoria locale (O8)
  parameter int NPREP = 4
) (
  input  logic        clk,
  input  logic        rst,
  input  logic        h_req, h_we,
  input  logic [31:0] h_addr,
  input  logic [63:0] h_wd,
  output logic        h_ack,
  output logic [63:0] h_rd,
  // stato del motore e segnali veri di scrittura di ogni core, per la traccia del banco di prova
  output logic        o_corre,
  output logic [1:0]  o_stato,
  output logic [31:0] o_ciclo,
  output logic [NX*NY-1:0]    t_wep, t_wen, t_mwe, t_xwe,
  output logic [NX*NY*11-1:0] t_wap,
  output logic [NX*NY*8-1:0]  t_wan,
  output logic [NX*NY*17-1:0] t_wdp, t_wdn,
  output logic [NX*NY*15-1:0] t_mwa,
  output logic [NX*NY*16-1:0] t_mwd, t_xslot, t_xval
);
  localparam int N = NX * NY;
  localparam logic [1:0] FERMO = 0, PREP = 1, CORSA = 2;

  logic [1:0]  stato;
  logic [31:0] vcpl, ciclo, nvc, pcnt;
  logic [4:0]  err;

  // ---------------------------------------------------------------- comandi dell'host
  wire macch = h_addr[31];
  wire [10:0] hc = h_addr[30:20];
  wire occupato = stato != FERMO;
  wire cmd_core = h_req && !macch && !occupato;
  wire cmd_vietato = h_req && occupato && (!macch || h_we);
  wire avvio = h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd1;

  // ---------------------------------------------------------------- controllo del Vcycle
  wire prep_inizio = stato == PREP && pcnt == 0;
  wire prep_fine = stato == PREP && pcnt == 32'(NPREP - 1);
  wire corre = stato == CORSA;
  logic [N-1:0] e_x, e_y, e_arr, e_vuota;
  always_ff @(posedge clk) begin
    if (rst) begin
      stato <= FERMO; vcpl <= '0; ciclo <= '0; nvc <= '0; pcnt <= '0; err <= '0;
    end else begin
      unique case (stato)
        FERMO: if (avvio) begin stato <= PREP; pcnt <= '0; end
        PREP: begin
          pcnt <= pcnt + 1;
          if (prep_fine) begin
            ciclo <= '0;
            if (vcpl == 0) begin stato <= FERMO; nvc <= nvc + 1; end
            else stato <= CORSA;
          end
        end
        CORSA: begin
          if (ciclo == vcpl - 1) begin stato <= FERMO; nvc <= nvc + 1; end
          else ciclo <= ciclo + 1;
        end
        default: stato <= FERMO;
      endcase
      if (h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd0) vcpl <= h_wd[31:0];
      err <= (err & ~((h_req && macch && h_we && !occupato && h_addr[3:0] == 4'd3) ? h_wd[4:0] : 5'b0))
             | {|e_vuota, |e_arr, |e_y, |e_x, cmd_vietato};
    end
  end
  assign o_corre = corre;
  assign o_stato = stato;
  assign o_ciclo = ciclo;

  // ---------------------------------------------------------------- core e nodi
  logic [N-1:0]  inj_v, arr_v, ox_v, oy_v;
  logic [10:0]   inj_dst [N], ox_dst [N], oy_dst [N];
  logic [7:0]    inj_rd [N], arr_rd [N], ox_rd [N], oy_rd [N];
  logic [15:0]   inj_val [N], arr_val [N], ox_val [N], oy_val [N];
  logic [63:0]   c_rd [N];
  generate
    for (genvar n = 0; n < N; n++) begin : g_core
      localparam int X = n % NX, Y = n / NX;
      localparam int NXM = ((X + NX - 1) % NX) + Y * NX;      // nodo x-1
      localparam int NYM = X + ((Y + NY - 1) % NY) * NX;      // nodo y-1
      fnx_core #(.L(L), .W(W), .MEM(MEM_MASK[n])) u_core (
        .clk(clk), .prep_inizio(prep_inizio), .prep(stato == PREP), .prep_fine(prep_fine), .corre(corre),
        .h_v(cmd_core && hc == 11'(n)), .h_we(h_we), .h_sp(h_addr[19:18]), .h_off(h_addr[17:0]), .h_wd(h_wd),
        .h_rd(c_rd[n]),
        .inj_v(inj_v[n]), .inj_dst(inj_dst[n]), .inj_rd(inj_rd[n]), .inj_val(inj_val[n]),
        .arr_v(arr_v[n]), .arr_rd(arr_rd[n]), .arr_val(arr_val[n]),
        .t_wep(t_wep[n]), .t_wen(t_wen[n]), .t_mwe(t_mwe[n]), .t_xwe(t_xwe[n]),
        .t_wap(t_wap[n*11 +: 11]), .t_wan(t_wan[n*8 +: 8]), .t_wdp(t_wdp[n*17 +: 17]), .t_wdn(t_wdn[n*17 +: 17]),
        .t_mwa(t_mwa[n*15 +: 15]), .t_mwd(t_mwd[n*16 +: 16]), .t_xslot(t_xslot[n*16 +: 16]),
        .t_xval(t_xval[n*16 +: 16]), .e_vuota(e_vuota[n]));
      fnx_nodo #(.NX(NX), .X(X), .Y(Y)) u_nodo (
        .clk(clk), .attivo(corre),
        .l_v(inj_v[n] && corre), .l_dst(inj_dst[n]), .l_rd(inj_rd[n]), .l_val(inj_val[n]),
        .ix_v(ox_v[NXM]), .ix_dst(ox_dst[NXM]), .ix_rd(ox_rd[NXM]), .ix_val(ox_val[NXM]),
        .iy_v(oy_v[NYM]), .iy_dst(oy_dst[NYM]), .iy_rd(oy_rd[NYM]), .iy_val(oy_val[NYM]),
        .ox_v(ox_v[n]), .ox_dst(ox_dst[n]), .ox_rd(ox_rd[n]), .ox_val(ox_val[n]),
        .oy_v(oy_v[n]), .oy_dst(oy_dst[n]), .oy_rd(oy_rd[n]), .oy_val(oy_val[n]),
        .a_v(arr_v[n]), .a_rd(arr_rd[n]), .a_val(arr_val[n]),
        .e_x(e_x[n]), .e_y(e_y[n]), .e_arr(e_arr[n]));
    end
  endgenerate

  // ---------------------------------------------------------------- risposta dell'host (ciclo dopo la richiesta)
  logic        q_macch;
  logic [10:0] q_core;
  logic [63:0] q_reg;
  always_ff @(posedge clk) begin
    h_ack <= h_req && !rst;
    q_macch <= macch;
    q_core <= hc;
    unique case (h_addr[3:0])
      4'd0: q_reg <= {32'b0, vcpl};
      4'd2: q_reg <= {62'b0, stato};
      4'd3: q_reg <= {59'b0, err};
      4'd4: q_reg <= {32'b0, ciclo};
      4'd5: q_reg <= {32'b0, nvc};
      default: q_reg <= '0;
    endcase
  end
  always_comb begin
    h_rd = q_macch ? q_reg : 64'b0;
    for (int n = 0; n < N; n++) if (!q_macch && 32'(q_core) == n) h_rd = c_rd[n];
  end
endmodule
