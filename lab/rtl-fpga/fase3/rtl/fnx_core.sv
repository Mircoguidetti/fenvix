// Core del motore, ISA v2 (docs/rtl-fpga/contratti/ISA.md), fase 3 P3 (docs/rtl-fpga/fase3/PROGETTO-fase3.md §4).
//
// Un core esegue il suo programma dall'inizio a ogni Vcycle, un'emissione per ciclo, in ordine, senza salti e senza
// blocchi. Tempi (deciso da Claude, da rivedere; PROGETTO-fase3.md §4):
//   ciclo t      emissione: l'istruzione è in `testa`; gli indirizzi a, b, c, d vanno alle 4 porte di lettura del banco
//                (lettura sincrona: il banco N4 li prende alla fine del ciclo t);
//   ciclo t+1    dati dei registri; ALU; per LLD l'indirizzo base + V[a] va alla memoria (letta alla fine di t+1);
//   ciclo t+2    stadio 2 (per LLD qui arriva la parola della memoria);
//   ...          stadi 3 .. L-1 (solo registri);
//   ciclo t+L-1  ultimo stadio: scrittura nel banco (pipeline), nella memoria (LST con predicato 1) o nel buffer degli
//                XSEND, alla fine del ciclo: visibile dal ciclo t+L (il banco legge il valore vecchio nello stesso ciclo
//                della scrittura); un SEND entra nel registro di uscita verso la rete, che lo vede al ciclo t+L.
//   Un arrivo dalla rete al ciclo c scrive la parte della rete alla fine di c: visibile da c+1 (ISA §4).
// Il core non controlla le regole strette (ISA §2 punto 5): le controlla il modello (PROGETTO-fase3.md §2).
//
// Banco dei registri: rf_diviso_rete256_lutram (lab/rtl-fpga/n4-memoria/banco-diviso/), usato così com'è:
// R = 2.048, Rn = 256 (pipeline 0-1.791, rete 1.792-2.047), 17 bit (riporto nel bit 16), 4 porte di lettura.
//
// Porta dell'host (N1, a motore fermo: la macchina la passa al core solo quando non corre). Spazi:
//   0 registri (off[10:0]; dato {C, V}): scrittura con la porta della pipeline (0-1.791) o della rete (1.792-2.047),
//     lettura con la porta di lettura 0;
//   1 memoria locale (off[14:0]); 2 programma (off[11:0], 64 bit);
//   3 controllo: off 0-31 tabella delle funzioni, 32 lunghezza del programma, 33 numero di XSEND dell'ultimo Vcycle,
//     4.096 + i voce i del buffer degli XSEND ({casella[15:0], valore[15:0]}).
// Lettura: richiesta al ciclo q, dato valido in `h_rd` al ciclo q+1.
module fnx_core #(
  parameter int L = 14,          // latenza (ISA §1); questo core vuole L >= 3
  parameter int W = 16384,       // parole della memoria locale
  parameter bit MEM = 1,         // 0: core senza memoria (O8; il banco rifiuta LLD/LST su un core così)
  parameter int P = 4096,        // parole di programma
  parameter int XD = 4096        // voci del buffer degli XSEND
) (
  input  logic        clk,
  // controllo dalla macchina
  input  logic        prep_inizio,   // primo ciclo della preparazione: azzera la lettura del programma
  input  logic        prep,          // preparazione (riempie la coda del programma)
  input  logic        prep_fine,     // ultimo ciclo della preparazione: prima istruzione in testa
  input  logic        corre,         // cicli 0 .. VCPL-1 del Vcycle
  // porta dell'host (solo a motore fermo)
  input  logic        h_v, h_we,
  input  logic [1:0]  h_sp,
  input  logic [17:0] h_off,
  input  logic [63:0] h_wd,
  output logic [63:0] h_rd,
  // rete: messaggio in uscita (valido al ciclo t+L) e arrivo (scritto alla fine del ciclo)
  output logic        inj_v,
  output logic [10:0] inj_dst,
  output logic [7:0]  inj_rd,
  output logic [15:0] inj_val,
  input  logic        arr_v,
  input  logic [7:0]  arr_rd,
  input  logic [15:0] arr_val,
  // segnali veri di scrittura, per la traccia del banco di prova
  output logic        t_wep, t_wen, t_mwe, t_xwe,
  output logic [10:0] t_wap,
  output logic [7:0]  t_wan,
  output logic [16:0] t_wdp, t_wdn,
  output logic [14:0] t_mwa,
  output logic [15:0] t_mwd,
  output logic [15:0] t_xslot, t_xval,
  output logic        e_vuota       // errore: la coda del programma era vuota quando serviva un'istruzione
);
  localparam int PB = $clog2(P);
  localparam int XB = $clog2(XD);
  localparam int WB = (W > 1) ? $clog2(W) : 1;

  // ---------------------------------------------------------------- codici (isa.csv)
  localparam logic [4:0] NOP = 0, SET = 1, ADD = 2, ADDC = 3, SUB = 4, SUBB = 5, GETC = 6, MUL = 7, MULH = 8,
    AND_ = 9, OR_ = 10, XOR_ = 11, SHL = 12, SHR = 13, SRA = 14, FSHR = 15, SLICE = 16, SEQ = 17, SLTU = 18,
    SLTS = 19, MUX = 20, LLD = 21, LST = 22, SEND = 23, XSEND = 24, LUT = 30;   // LUT: codici 30 e 31 (63:60 = 1111)

  // ---------------------------------------------------------------- programma, coda, testa
  logic [63:0] im [0:P-1] /*verilator public_flat_rw*/;
  logic [PB:0] plen /*verilator public_flat_rw*/;      // parole di programma (0 .. P)
  logic [PB:0] pc;
  logic [PB-1:0] im_ra;
  logic [63:0] im_q;
  logic        im_vq;                 // im_q porta una parola chiesta dalla lettura del programma
  logic [63:0] coda [0:3];
  logic [1:0]  c_testa, c_coda;
  logic [2:0]  c_n;
  logic [63:0] testa;
  logic        testa_v;               // testa porta un'istruzione del programma (non un'attesa dopo la fine)
  logic [15:0] resto;                 // cicli che restano alla testa (NOP #n dura n cicli)

  wire  [4:0] op_t = (testa[63:60] == 4'hF) ? LUT : testa[63:59];
  wire        fine_testa = (resto <= 16'd1);                         // la testa finisce in questo ciclo
  wire        prendi = (corre && fine_testa) || prep_fine;           // carica la testa dalla coda alla fine del ciclo
  wire        togli = prendi && (c_n != 0);
  wire        metti = im_vq;
  wire [2:0]  credito = c_n + {2'b0, im_vq} - {2'b0, togli};
  wire        leggi_pr = (prep || corre) && !prep_inizio && (pc < plen) && (credito < 3'd4);

  always_ff @(posedge clk) begin
    if (h_v && h_we && h_sp == 2'd2) im[h_off[PB-1:0]] <= h_wd;
    im_q <= im[(h_v && h_sp == 2'd2) ? h_off[PB-1:0] : im_ra];
  end
  assign im_ra = pc[PB-1:0];

  always_ff @(posedge clk) begin
    if (prep_inizio) begin
      pc <= '0; c_n <= '0; c_testa <= '0; c_coda <= '0; im_vq <= 1'b0;
      testa <= '0; testa_v <= 1'b0; resto <= 16'd1;
    end else begin
      im_vq <= leggi_pr;
      if (leggi_pr) pc <= pc + 1'b1;
      if (metti) begin coda[c_coda] <= im_q; c_coda <= c_coda + 1'b1; end
      if (togli) c_testa <= c_testa + 1'b1;
      c_n <= c_n + {2'b0, metti} - {2'b0, togli};
      if (prendi) begin
        if (c_n != 0) begin
          testa <= coda[c_testa]; testa_v <= 1'b1;
          resto <= (coda[c_testa][63:59] == NOP) ? coda[c_testa][47:32] : 16'd1;
        end else begin
          testa <= '0; testa_v <= 1'b0; resto <= 16'd1;         // dopo la fine del programma: attesa
        end
      end else if (corre) resto <= resto - 1'b1;
    end
  end
  // la coda vuota quando serve un'istruzione e il programma non è finito è un errore del core (bolla)
  assign e_vuota = prendi && (c_n == 0) && ((pc < plen) || im_vq);

  // ---------------------------------------------------------------- banco dei registri (N4, così com'è)
  logic        wep, wen;
  logic [10:0] wap;
  logic [7:0]  wan;
  logic [16:0] wdp, wdn;
  logic [10:0] ra0, ra1, ra2, ra3;
  /* verilator lint_off UNUSEDSIGNAL */
  logic [16:0] rd0, rd1, rd2, rd3;         // riporto letto solo da a (GETC) e da c (ADDC, SUBB)
  /* verilator lint_on UNUSEDSIGNAL */
  rf_diviso_rete256_lutram u_rf (.clk(clk), .wep(wep), .wap(wap), .wdp(wdp), .wen(wen), .wan(wan), .wdn(wdn),
    .ra0(ra0), .ra1(ra1), .ra2(ra2), .ra3(ra3), .rd0(rd0), .rd1(rd1), .rd2(rd2), .rd3(rd3));

  wire emette = corre && testa_v && (op_t != NOP);
  assign ra0 = corre ? testa[47:37] : h_off[10:0];          // a (a motore fermo: lettura dell'host)
  assign ra1 = testa[36:26];                                 // b
  assign ra2 = testa[25:15];                                 // c
  assign ra3 = testa[14:4];                                  // d

  // ---------------------------------------------------------------- stadio 1 (ciclo t+1)
  logic        s1_v;
  logic [4:0]  s1_op;
  logic [10:0] s1_rd, s1_core;
  logic [15:0] s1_imm, s1_slot;
  logic [3:0]  s1_k, s1_k2;
  logic [4:0]  s1_lo, s1_w, s1_f;
  logic [14:0] s1_base;
  always_ff @(posedge clk) begin
    s1_v <= emette;
    s1_op <= op_t;
    s1_rd <= testa[58:48];
    s1_imm <= testa[47:32];
    s1_k <= testa[29:26];                  // k di SHL/SHR/SRA (36:26, valore <= 15)
    s1_k2 <= testa[18:15];                 // k di FSHR (25:15)
    s1_lo <= testa[30:26];                 // lo (36:26, <= 16)
    s1_w <= testa[19:15];                  // w (25:15, <= 16)
    s1_f <= {testa[59], testa[3:0]};
    s1_base <= testa[14:0];
    s1_core <= testa[36:26];
    s1_slot <= testa[36:21];
  end

  // tabella delle funzioni
  logic [15:0] tab [0:31] /*verilator public_flat_rw*/;

  wire [15:0] A = rd0[15:0], B = rd1[15:0], Cv = rd2[15:0], D = rd3[15:0];
  wire        Cc = rd2[16];
  logic [16:0] alu;                       // {riporto, valore}
  logic [31:0] prod;
  /* verilator lint_off UNUSEDSIGNAL */
  logic [31:0] dop;                        // FSHR: servono i 16 bit bassi
  /* verilator lint_on UNUSEDSIGNAL */
  logic [15:0] lut_o, tl;
  always_comb begin
    prod = {16'b0, A} * {16'b0, B};
    dop = {B, A} >> s1_k2;
    tl = tab[s1_f];
    for (int i = 0; i < 16; i++) lut_o[i] = tl[{D[i], Cv[i], B[i], A[i]}];
    unique case (s1_op)
      SET:   alu = {1'b0, s1_imm};
      ADD:   alu = {1'b0, A} + {1'b0, B};
      ADDC:  alu = {1'b0, A} + {1'b0, B} + {16'b0, Cc};
      SUB:   alu = {({1'b0, A} < {1'b0, B}), A - B};
      SUBB:  alu = {({1'b0, A} < ({1'b0, B} + {16'b0, Cc})), A - B - {15'b0, Cc}};
      GETC:  alu = {16'b0, rd0[16]};
      MUL:   alu = {1'b0, prod[15:0]};
      MULH:  alu = {1'b0, prod[31:16]};
      AND_:  alu = {1'b0, A & B};
      OR_:   alu = {1'b0, A | B};
      XOR_:  alu = {1'b0, A ^ B};
      SHL:   alu = {1'b0, A << s1_k};
      SHR:   alu = {1'b0, A >> s1_k};
      SRA:   alu = {1'b0, $signed(A) >>> s1_k};
      FSHR:  alu = {1'b0, dop[15:0]};
      SLICE: alu = {1'b0, 16'((A >> s1_lo) & 16'((17'h1 << s1_w) - 17'h1))};
      SEQ:   alu = {16'b0, A == B};
      SLTU:  alu = {16'b0, A < B};
      SLTS:  alu = {16'b0, $signed(A) < $signed(B)};
      MUX:   alu = {1'b0, Cv[0] ? A : B};
      LUT:   alu = {1'b0, lut_o};
      default: alu = {1'b0, A};           // SEND, XSEND: valore di a; LST: valore di b (sotto)
    endcase
  end

  // memoria locale
  logic [15:0] mem [0:W-1] /*verilator public_flat_rw*/;
  wire  [15:0] ind = {1'b0, s1_base} + A;                    // base + V[a] (< W in un programma valido)
  logic [15:0] mem_q;

  // ---------------------------------------------------------------- stadi 2 .. L-1
  // tipo: 0 niente, 1 registro della pipeline, 2 LLD (valore dalla memoria allo stadio 2), 3 LST, 4 SEND, 5 XSEND
  localparam int NS = L;                   // indici 2 .. L-1 usati
  logic [2:0]  st_t   [2:NS-1];
  logic [15:0] st_chi [2:NS-1];            // registro, indirizzo, casella o core di arrivo
  logic [7:0]  st_rd  [2:NS-1];            // SEND: registro di arrivo meno 1.792
  logic [16:0] st_val [2:NS-1];
  logic        st_pr  [2:NS-1];            // LST: predicato
  logic [2:0]  t1;
  logic [15:0] chi1;
  always_comb begin
    t1 = 3'd0; chi1 = {5'b0, s1_rd};
    if (s1_v) begin
      unique case (s1_op)
        LLD:   begin t1 = 3'd2; end
        LST:   begin t1 = 3'd3; chi1 = ind; end
        SEND:  begin t1 = 3'd4; chi1 = {5'b0, s1_core}; end
        XSEND: begin t1 = 3'd5; chi1 = s1_slot; end
        default: t1 = 3'd1;
      endcase
    end
  end
  always_ff @(posedge clk) begin
    st_t[2] <= t1;
    st_chi[2] <= chi1;
    st_rd[2] <= s1_rd[7:0];
    st_val[2] <= (s1_op == LST) ? {1'b0, B} : alu;
    st_pr[2] <= Cv[0];
  end
  // stadio 2 con la parola della memoria per LLD
  wire [16:0] val2 = (st_t[2] == 3'd2) ? {1'b0, mem_q} : st_val[2];
  wire [2:0]  tip2 = (st_t[2] == 3'd2) ? 3'd1 : st_t[2];
  generate
    for (genvar j = 3; j <= NS - 1; j++) begin : g_st
      always_ff @(posedge clk) begin
        st_t[j]   <= (j == 3) ? tip2 : st_t[j-1];
        st_chi[j] <= st_chi[j-1];
        st_rd[j]  <= st_rd[j-1];
        st_val[j] <= (j == 3) ? val2 : st_val[j-1];
        st_pr[j]  <= st_pr[j-1];
      end
    end
  endgenerate
  localparam int U = NS - 1;               // ultimo stadio, ciclo t+L-1
  wire [2:0]  tu   = (U == 2) ? tip2 : st_t[U];
  wire [16:0] vu   = (U == 2) ? val2 : st_val[U];
  wire        tu_v = corre;                // a motore fermo il core non scrive (la pipeline è vuota in un programma valido)

  // ---------------------------------------------------------------- scritture
  wire h_reg_w = h_v && h_we && h_sp == 2'd0;
  wire h_alta = h_off[10:8] == 3'b111;     // registri 1.792-2.047: parte della rete
  always_comb begin
    if (tu_v) begin
      wep = (tu == 3'd1); wap = st_chi[U][10:0]; wdp = vu;
      wen = arr_v;        wan = arr_rd;         wdn = {1'b0, arr_val};
    end else begin
      wep = h_reg_w && !h_alta; wap = h_off[10:0]; wdp = h_wd[16:0];
      wen = h_reg_w && h_alta;  wan = h_off[7:0];  wdn = h_wd[16:0];
    end
  end

  // memoria: lettura (LLD alla fine di t+1, o host), scrittura (LST alla fine di t+L-1, o host)
  wire        m_we = tu_v ? (tu == 3'd3 && st_pr[U]) : (h_v && h_we && h_sp == 2'd1);
  wire [15:0] m_wa = tu_v ? st_chi[U] : {1'b0, h_off[14:0]};
  wire [15:0] m_wd = tu_v ? vu[15:0] : h_wd[15:0];
  wire [15:0] m_ra = corre ? ind : {1'b0, h_off[14:0]};
  generate
    if (MEM) begin : g_mem
      always_ff @(posedge clk) begin
        if (m_we && m_wa < 16'(W)) mem[m_wa[WB-1:0]] <= m_wd;
        mem_q <= (m_ra < 16'(W)) ? mem[m_ra[WB-1:0]] : 16'd0;
      end
    end else begin : g_senza
      assign mem_q = 16'd0;
    end
  endgenerate

  // buffer degli XSEND
  logic [31:0] xb [0:XD-1] /*verilator public_flat_rw*/;
  logic [XB:0] xn /*verilator public_flat_rw*/;
  wire x_we = tu_v && tu == 3'd5;
  always_ff @(posedge clk) begin
    if (prep_inizio) xn <= '0;
    else if (x_we) begin xb[xn[XB-1:0]] <= {st_chi[U], vu[15:0]}; xn <= xn + 1'b1; end
  end

  // uscita verso la rete: registrata alla fine di t+L-1, vista dalla rete al ciclo t+L
  always_ff @(posedge clk) begin
    inj_v <= tu_v && tu == 3'd4;
    inj_dst <= st_chi[U][10:0];
    inj_rd <= st_rd[U];
    inj_val <= vu[15:0];
  end

  // tabella e lunghezza: scritte dall'host
  always_ff @(posedge clk) begin
    if (h_v && h_we && h_sp == 2'd3) begin
      if (h_off[17:5] == 0) tab[h_off[4:0]] <= h_wd[15:0];
      else if (h_off == 18'd32) plen <= h_wd[PB:0];
    end
  end

  // lettura dell'host: dato al ciclo dopo la richiesta
  logic [1:0]  q_sp;
  logic [63:0] q_ctl;
  always_ff @(posedge clk) begin
    q_sp <= h_sp;
    if (h_off[17:5] == 0) q_ctl <= {48'b0, tab[h_off[4:0]]};
    else if (h_off == 18'd32) q_ctl <= 64'(plen);
    else if (h_off == 18'd33) q_ctl <= 64'(xn);
    else if (h_off >= 18'd4096 && h_off < 18'(4096 + XD)) q_ctl <= {32'b0, xb[h_off[XB-1:0]]};
    else q_ctl <= '0;
  end
  always_comb begin
    unique case (q_sp)
      2'd0: h_rd = {47'b0, rd0};
      2'd1: h_rd = {48'b0, mem_q};
      2'd2: h_rd = im_q;
      default: h_rd = q_ctl;
    endcase
  end

  // traccia: i segnali veri di scrittura
  assign t_wep = wep; assign t_wap = wap; assign t_wdp = wdp;
  assign t_wen = wen; assign t_wan = wan; assign t_wdn = wdn;
  assign t_mwe = MEM ? m_we : 1'b0; assign t_mwa = m_wa[14:0]; assign t_mwd = m_wd;
  assign t_xwe = x_we; assign t_xslot = st_chi[U]; assign t_xval = vu[15:0];

  initial begin
    if (L < 3) $fatal(1, "fnx_core: L = %0d, serve L >= 3", L);
  end
endmodule
