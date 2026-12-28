// Core del motore, ISA v4 con un Vcycle alla volta (V = 1). docs/rtl-fpga/isa-v4/ISA-v4.md,
// docs/rtl-fpga/core-v4/PROGETTO-core-v4.md §2.1. Nasce da fase3/rtl/fnx_core.sv: stessa pipeline e stessi tempi.
//
//   ciclo t      emissione: l'istruzione è in `testa`; a, b, c, d vanno alle 4 porte di lettura del banco;
//   ciclo t+1    registri, ALU; LLD e XRCV chiedono la loro parola (letta alla fine di t+1);
//   ciclo t+2    stadio 2: qui entrano la parola della memoria e quella della cassetta;
//                da 5 stadi in su (`SPLIT`, 26/12/2026) lo stesso lavoro è diviso in più cicli: t+1 si leggono solo i registri; t+2 ALU, indirizzo e memoria;
//                t+3 la parola della memoria va in un registro suo; t+4 la scelta. La cassetta si legge sempre in t+1. Fuori dal core non cambia nessun ciclo;
//   ciclo t+L-1  ultimo stadio: scritture alla fine del ciclo, visibili da t+L; un SEND entra in rete al ciclo t+L;
//                un XSEND mette il valore nella coda verso la raccolta.
//
// Cosa cambia dalla v2:
//   - i periodi sono attaccati: la lettura del programma riparte da sola, la prima parola va in testa al ciclo `fine`;
//   - il core emette solo con `av`; quando manca (pausa) la testa resta ferma e tutto il resto va avanti (ISA §5.3);
//   - i registri delle zone doppie: il bit basso del nome fa XOR con la parità del periodo, entrando in testa (ISA §2.3);
//   - la cassetta e XRCV; la coda degli XSEND al posto del buffer letto dall'host.
//
// Porta dell'host, a motore fermo (`attivo` = 0). Spazi: 0 registri, 1 memoria, 2 programma, 3 controllo: 0-31 tabella
// delle funzioni, 32 lunghezza del programma, 33 Rd, 34 parole di memoria del core (sola lettura; 0: senza memoria), 8.192 + 2 · posto + copia cassetta. Dato al ciclo dopo la richiesta.
//
// Program and local memory are in the URAMs, one each with W = 16,384 and P = 4,096 (docs/rtl-fpga/cl-v4-exchange/RISULTATI.md).
module fnx4_core #(
  parameter int L = 14,          // latenza; L >= 3
  parameter int W = 16384,       // parole della memoria locale
  parameter bit MEM = 1,         // 0: core senza memoria (il caricatore rifiuta LLD e LST su un core così)
  parameter int P = 4096,        // parole di programma
  parameter int CP = 256,        // posti di cassetta (due copie l'uno)
  parameter int XF = 512,        // posti nella coda degli XSEND
  parameter CAS_STYLE = "block", // the mailbox: "block" in half a block RAM, "distributed" in the LUTs. Same cycles, same values
  parameter int LANE = 0         // the number of the lane (CORSIA-v4.md), whose messages do not go into the torus; 0: there is no lane
) (
  input  logic        clk,
  // dalla macchina
  input  logic        prep_inizio,   // primo ciclo della preparazione, una volta per corsa
  input  logic        prep_fine,     // ultimo ciclo della preparazione: prima istruzione in testa
  input  logic        attivo,        // motore non fermo
  input  logic        av,            // i core emettono in questo ciclo
  input  logic        fine,          // con av: è l'ultimo ciclo del periodo
  input  logic        j0,            // bit basso di j alla partenza della corsa
  input  logic [8:0]  rnd,           // registri doppi della parte della rete (0 .. 256)
  // porta dell'host
  input  logic        h_v, h_we,
  input  logic [1:0]  h_sp,
  input  logic [17:0] h_off,
  input  logic [63:0] h_wd,
  output logic [63:0] h_rd,
  // rete
  output logic        inj_v,
  output logic [10:0] inj_dst,
  output logic [7:0]  inj_rd,
  output logic [15:0] inj_val,
  output logic        lane_v,        // a message for the lane, in the same cycle: register {lane_port, inj_rd}, value inj_val
  output logic [2:0]  lane_port,
  input  logic        arr_v,
  input  logic [7:0]  arr_rd,
  input  logic [15:0] arr_val,
  // coda degli XSEND: `x_testa` è il valore più vecchio, `x_togli` lo toglie
  output logic [15:0] x_testa,
  input  logic        x_togli,
  // consegna: scrittura nella cassetta, {posto, copia}
  input  logic        cw_v,
  input  logic [11:0] cw_a,
  input  logic [15:0] cw_d,
  // segnali veri di scrittura, per il banco di prova
  output logic        t_wep, t_wen, t_mwe, t_xwe,
  output logic [10:0] t_wap,
  output logic [7:0]  t_wan,
  output logic [16:0] t_wdp, t_wdn,
  output logic [14:0] t_mwa,
  output logic [15:0] t_mwd,
  output logic [15:0] t_xval,
  // errori
  output logic        e_vuota,       // la coda del programma era vuota, o il programma è più lungo del periodo
  output logic        e_piena,       // coda degli XSEND piena: valore perso
  output logic        e_secca        // la raccolta ha tolto un valore che non c'era
);
  localparam int PB = $clog2(P);
  localparam int CB = $clog2(2 * CP);
  localparam int XB = $clog2(XF);
  // With 5 stages or more the two that only waited do a part of the work (docs/rtl-fpga/clock-250/PIANO-2.md). The memory is read one cycle later than with 3 or 4: a word with a
  // write in flight may not be read (ISA-v4 §2), so a program cannot tell
  localparam bit SPLIT = L >= 5;
  localparam int F = SPLIT ? 3 : 2;        // first stage of the chain st_*: the result of the ALU
  localparam int M = SPLIT ? 4 : 2;        // the stage where the word of the memory comes in
  // The step on a source (docs/rtl-fpga/rich-instructions/CONTRATTO.md): with 5 stages or more a word of program has 72 bits, a row of a URAM. Without a step the 8 more are 0,
  // and the word is the one of before. With 3 or 4 stages there is no step, and a word has 64
  localparam int WB = SPLIT ? 72 : 64;

  // ---------------------------------------------------------------- codici (isa-v4.csv)
  localparam logic [4:0] NOP = 0, SET = 1, ADDC = 3, SUBB = 5, GETC = 6, SHL = 12, SHR = 13, SRA = 14, SLICE = 16,
    MUX = 20, LLD = 21, LST = 22, SEND = 23, XSEND = 24, XRCV = 25, LUT = 30;

  // ---------------------------------------------------------------- zone doppie: quali campi hanno il bit che gira
  logic [11:0] rd_doppi;                  // Rd del core (0 .. 1.792)
  function automatic logic doppio(input logic [10:0] r);
    doppio = ({1'b0, r} < rd_doppi) || (r[10:8] == 3'b111 && {1'b0, r[7:0]} < rnd);
  endfunction
  // {rd, a, b, c, d}: il campo è un registro in questa istruzione?
  function automatic logic [4:0] registri(input logic [63:0] w);
    logic [4:0] op;
    op = (w[63:60] == 4'hF) ? LUT : w[63:59];
    registri[4] = op != NOP && op != LST && op != XSEND;
    registri[3] = op != NOP && op != SET && op != XRCV;
    registri[2] = registri[3] && !(op == GETC || op == SHL || op == SHR || op == SRA || op == SLICE || op == LLD ||
                                   op == SEND || op == XSEND);
    registri[1] = op == ADDC || op == SUBB || op == MUX || op == LST || op == LUT;
    registri[0] = op == LUT;
  endfunction

  // ---------------------------------------------------------------- programma, coda, testa
  typedef struct packed {
    logic        primo;                   // prima parola del periodo
    logic        ultimo;                  // ultima parola del periodo
    logic [4:0]  gira;                    // campi {rd, a, b, c, d} in una zona doppia
    logic [WB-1:0] w;
  } voce_t;
  (* ram_style = "ultra" *) logic [WB-1:0] im [0:P-1];
  logic [PB:0] plen;                      // parole di programma (0 .. P)
  logic [PB:0] pc;
  logic [WB-1:0] im_q;
  logic [7:0]  high = 8'd0;               // bits 71:64 of the next word that the host writes: they wait for the next write in the program, wherever it is; another access to this core, or the reset, clears them
  logic        im_vq, im_primo, im_ultimo;
  voce_t       coda [0:3];
  logic [1:0]  c_testa, c_coda;
  logic [2:0]  c_n;
  logic [WB-1:0] testa;
  logic        testa_v;                   // testa porta un'istruzione del programma
  logic        par;                       // parità del periodo dell'istruzione in testa
  logic        finito;                    // tutte le parole di questo periodo sono già passate in testa
  logic [15:0] resto;                     // cicli che restano alla testa (NOP #n dura n cicli)

  wire  [4:0] op_t = (testa[63:60] == 4'hF) ? LUT : testa[63:59];
  wire        fine_testa = resto <= 16'd1;
  wire        inizia = prep_fine || (av && fine);                    // dal ciclo dopo comincia un periodo
  wire        carica = prep_fine || (av && fine_testa);              // la testa è libera alla fine del ciclo
  wire voce_t prossima = coda[c_testa];
  wire        togli = carica && (c_n != 0) && (inizia || !prossima.primo);
  wire [2:0]  credito = c_n + {2'b0, im_vq} - {2'b0, togli};
  wire        ultima_pc = (pc + 1'b1) == plen;
  wire        leggi_pr = attivo && !prep_inizio && (plen != 0) && (credito < 3'd4);

  always_ff @(posedge clk) begin
    if (h_v && h_we && h_sp == 2'd2 && !(SPLIT && h_off[17])) im[h_off[PB-1:0]] <= WB'({high, h_wd});
    if (h_v) high <= (SPLIT && h_we && h_sp == 2'd2 && h_off[17]) ? h_wd[7:0] : 8'd0;
    im_q <= im[(h_v && h_sp == 2'd2) ? h_off[PB-1:0] : pc[PB-1:0]];
  end

  wire [4:0] im_reg = registri(im_q[63:0]);   // a LUT with a step has no source d: there bit 4, the only one that `giro[0]` turns, belongs to no field
  voce_t     nuova;
  always_comb begin
    nuova.primo = im_primo;
    nuova.ultimo = im_ultimo;
    nuova.w = im_q;
    nuova.gira = im_reg & {doppio(im_q[58:48]), doppio(im_q[47:37]), doppio(im_q[36:26]), doppio(im_q[25:15]),
                           doppio(im_q[14:4])};
  end

  wire       par_n = (togli && prossima.primo) ? ~par : par;
  wire [4:0] giro = prossima.gira & {5{par_n}};
  always_ff @(posedge clk) begin
    im_primo <= pc == 0;
    im_ultimo <= ultima_pc;
    if (prep_inizio) begin
      pc <= '0; c_n <= '0; c_testa <= '0; c_coda <= '0; im_vq <= 1'b0;
      testa <= '0; testa_v <= 1'b0; resto <= 16'd1; par <= ~j0; finito <= 1'b1;
    end else begin
      im_vq <= leggi_pr;
      if (leggi_pr) pc <= ultima_pc ? '0 : pc + 1'b1;
      if (im_vq) begin coda[c_coda] <= nuova; c_coda <= c_coda + 1'b1; end
      if (togli) c_testa <= c_testa + 1'b1;
      c_n <= c_n + {2'b0, im_vq} - {2'b0, togli};
      par <= par_n;
      if (togli) begin
        testa <= prossima.w ^ WB'({15'b0, giro[4], 10'b0, giro[3], 10'b0, giro[2], 10'b0, giro[1], 10'b0, giro[0], 4'b0});
        testa_v <= 1'b1;
        finito <= prossima.ultimo;
        resto <= (prossima.w[63:59] == NOP) ? prossima.w[47:32] : 16'd1;
      end else if (carica) begin
        testa <= '0; testa_v <= 1'b0; resto <= 16'd1;                // programma finito: si aspetta il periodo dopo
      end else if (av) resto <= resto - 1'b1;
    end
  end
  // manca un'istruzione, oppure il periodo ricomincia e il programma non è finito (più lungo di VCPL, anche in mezzo a un NOP)
  assign e_vuota = (plen != 0) && ((av && fine && !fine_testa) || carica && ((c_n == 0) ? (inizia || !finito) : (inizia && !prossima.primo)));

  // ---------------------------------------------------------------- banco dei registri (N4, così com'è)
  logic        wep, wen;
  logic [10:0] wap;
  logic [7:0]  wan;
  logic [16:0] wdp, wdn;
  logic [16:0] rd0, rd1, rd2, rd3;
  rf_diviso_rete256_lutram u_rf (.clk(clk), .wep(wep), .wap(wap), .wdp(wdp), .wen(wen), .wan(wan), .wdn(wdn),
    .ra0(attivo ? testa[47:37] : h_off[10:0]), .ra1(testa[36:26]), .ra2(testa[25:15]), .ra3(testa[14:4]),
    .rd0(rd0), .rd1(rd1), .rd2(rd2), .rd3(rd3));

  // ---------------------------------------------------------------- stadio 1 (ciclo t+1)
  logic        s1_v, s1_par;
  logic [4:0]  s1_op;
  logic [10:0] s1_rd, s1_core;
  logic        s1_to_lane;
  logic [15:0] s1_imm;
  logic [3:0]  s1_k, s1_k2;
  logic [4:0]  s1_lo, s1_w, s1_f;
  logic [14:0] s1_base;
  always_ff @(posedge clk) begin
    s1_v <= av && testa_v && (op_t != NOP);
    s1_op <= op_t;
    s1_par <= par;
    s1_rd <= testa[58:48];
    s1_imm <= testa[47:32];                // SET; XRCV: #posto nei bit 47:37
    s1_k <= testa[29:26];                  // k di SHL/SHR/SRA (36:26, valore <= 15)
    s1_k2 <= testa[18:15];                 // k di FSHR (25:15)
    s1_lo <= testa[30:26];                 // lo (36:26, <= 16)
    s1_w <= testa[19:15];                  // w (25:15, <= 16)
    s1_f <= {testa[59], testa[3:0]};
    s1_base <= testa[14:0];
    s1_core <= testa[36:26];
    s1_to_lane <= testa[36:26] == 11'(LANE);
  end
  // the instruction that is calculated, with its four values: registers of stage 2 with SPLIT, the ones of stage 1 without
  logic        s2_v, s2_to_lane;
  logic [4:0]  s2_op, s2_lo, s2_w, s2_f;
  logic [10:0] s2_rd, s2_core;
  logic [15:0] s2_imm;
  logic [3:0]  s2_k, s2_k2;
  logic [14:0] s2_base;
  logic [16:0] v0, v1, v2, v3;
  wire         s2_lane = LANE != 0 && s2_to_lane;                       // the message is for the lane
  generate
    if (SPLIT) begin : g_split
      // the step, in the cycle in which the registers are read: ((x >> lo) & (2^w - 1)) << pos of one source is x turned right by lo - pos places, and a mask that is ready
      // before the value is. A MUX looks at any bit of c
      logic [1:0]  s1_which;                                            // 0 none, 1 a, 2 b, 3 c
      logic [3:0]  s1_rot, s1_bit;
      logic [15:0] s1_mask;
      always_ff @(posedge clk) begin
        s1_which <= testa[71:70]; s1_rot <= testa[69:66];
        s1_mask <= (16'hFFFF >> (4'd15 - {testa[65:64], testa[14:13]})) << testa[12:9];
        s1_bit <= (op_t == MUX) ? testa[8:5] : 4'd0;
      end
      wire [15:0] from = (s1_which == 2'd1) ? rd0[15:0] : (s1_which == 2'd2) ? rd1[15:0] : rd2[15:0];
      wire [16:0] step = {1'b0, 16'({from, from} >> s1_rot) & s1_mask};
      always_ff @(posedge clk) begin
        s2_v <= s1_v; s2_to_lane <= s1_to_lane; s2_op <= s1_op; s2_lo <= s1_lo; s2_w <= s1_w; s2_f <= s1_f; s2_rd <= s1_rd; s2_core <= s1_core;
        s2_imm <= s1_imm; s2_k <= s1_k; s2_k2 <= s1_k2; s2_base <= s1_base;
        v0 <= (s1_which == 2'd1) ? step : rd0;
        v1 <= (s1_which == 2'd2) ? step : rd1;
        v2 <= (s1_which == 2'd3) ? step : {rd2[16:1], rd2[{1'b0, s1_bit}]};
        v3 <= rd3;
      end
    end else begin : g_whole
      assign {s2_v, s2_to_lane, s2_op, s2_lo, s2_w, s2_f, s2_rd, s2_core} = {s1_v, s1_to_lane, s1_op, s1_lo, s1_w, s1_f, s1_rd, s1_core};
      assign {s2_imm, s2_k, s2_k2, s2_base} = {s1_imm, s1_k, s1_k2, s1_base};
      assign {v0, v1, v2, v3} = {rd0, rd1, rd2, rd3};
    end
  endgenerate
  wire h_scrive = h_v && h_we && !attivo;  // scritture dell'host, solo a motore fermo
  logic [15:0] tab_rd;                     // tabella delle funzioni, per l'host
  logic [16:0] alu;
  fnx4_alu u_alu (.clk(clk), .tab_we(h_scrive && h_sp == 2'd3 && h_off[17:5] == 0), .tab_a(h_off[4:0]), .tab_wd(h_wd[15:0]), .tab_rd(tab_rd),
    .s1_op(s2_op), .s1_imm(s2_imm), .s1_k(s2_k), .s1_k2(s2_k2), .s1_lo(s2_lo), .s1_w(s2_w), .s1_f(s2_f),
    .rd0(v0), .rd1(v1), .rd2(v2), .rd3(v3), .ris(alu));

  // memoria locale e cassetta: indirizzi allo stadio 1, parola allo stadio 2
  // local memory: rows of 4 words, the shape of a URAM. Word a is quarter a[1:0] of row a / 4; a write changes one quarter
  localparam int RIGHE = (W + 3) / 4;
  localparam int RB = (RIGHE > 1) ? $clog2(RIGHE) : 1;
  (* ram_style = "ultra" *) logic [63:0] mem [0:RIGHE-1] /*verilator public_flat_rw*/;
  (* ram_style = CAS_STYLE *) logic [15:0] cas [0:2*CP-1] /*verilator public_flat_rw*/;
  wire  [15:0] ind = {1'b0, s2_base} + v0[15:0];            // base + V[a] (< W in un programma valido)
  logic [15:0] mem_q, cas_q;

  // ---------------------------------------------------------------- stadi F .. L-1
  // tipo: 0 niente, 1 registro, 2 LLD, 3 LST con predicato 1, 4 SEND, 5 XSEND, 6 XRCV, 7 SEND to the lane
  logic [2:0]  st_t   [F:L-1];
  logic [15:0] st_chi [F:L-1];             // registro, indirizzo o core di arrivo
  logic [7:0]  st_rd  [F:L-1];             // SEND: registro di arrivo meno 1.792
  logic [16:0] st_val [F:L-1];
  logic [2:0]  t1;
  logic [15:0] chi1;
  always_comb begin
    t1 = 3'd0; chi1 = {5'b0, s2_rd};
    if (s2_v) begin
      unique case (s2_op)
        LLD:   t1 = 3'd2;
        LST:   begin t1 = v2[0] ? 3'd3 : 3'd0; chi1 = ind; end
        SEND:  begin t1 = s2_lane ? 3'd7 : 3'd4; chi1 = {5'b0, s2_lane ? {8'b0, s2_rd[10:8]} : s2_core}; end
        XSEND: t1 = 3'd5;
        XRCV:  t1 = 3'd6;
        default: t1 = 3'd1;
      endcase
    end
  end
  always_ff @(posedge clk) begin
    st_t[F] <= t1;
    st_chi[F] <= chi1;
    st_rd[F] <= s2_rd[7:0];
    st_val[F] <= (s2_op == LST) ? {1'b0, v1[15:0]} : alu;
  end
  // the two words that were read: with SPLIT a cycle more, so the memory goes straight into a register and the mailbox comes in with its instruction, one stage before the memory
  logic [15:0] mem_v, cas_v;
  generate
    if (SPLIT) begin : g_later  always_ff @(posedge clk) begin mem_v <= mem_q; cas_v <= cas_q; end  end
    else begin : g_now  assign mem_v = mem_q; assign cas_v = cas_q;  end
  endgenerate
  wire [16:0] val_cas = (st_t[F] == 3'd6) ? {1'b0, cas_v} : st_val[F];
  wire [16:0] val_all = (st_t[M] == 3'd2) ? {1'b0, mem_v} : SPLIT ? st_val[M] : val_cas;
  wire [2:0]  t_all = (st_t[M] == 3'd2 || st_t[M] == 3'd6) ? 3'd1 : st_t[M];
  generate
    for (genvar i = F + 1; i <= L - 1; i++) begin : g_st
      always_ff @(posedge clk) begin
        st_t[i]   <= (i == M + 1) ? t_all : st_t[i-1];
        st_chi[i] <= st_chi[i-1];
        st_rd[i]  <= st_rd[i-1];
        st_val[i] <= (i == M + 1) ? val_all : (i == F + 1) ? val_cas : st_val[i-1];
      end
    end
  endgenerate
  localparam int U = L - 1;                // ultimo stadio, ciclo t+L-1
  wire [2:0]  tu = (U == M) ? t_all : st_t[U];
  wire [16:0] vu = (U == M) ? val_all : st_val[U];

  // ---------------------------------------------------------------- scritture
  wire h_reg_w = h_scrive && h_sp == 2'd0;
  wire h_alta = h_off[10:8] == 3'b111;     // registri 1.792-2.047: parte della rete
  always_comb begin
    if (attivo) begin
      wep = (tu == 3'd1); wap = st_chi[U][10:0]; wdp = vu;
      wen = arr_v;        wan = arr_rd;          wdn = {1'b0, arr_val};
    end else begin
      wep = h_reg_w && !h_alta; wap = h_off[10:0]; wdp = h_wd[16:0];
      wen = h_reg_w && h_alta;  wan = h_off[7:0];  wdn = h_wd[16:0];
    end
  end

  wire        m_we = attivo ? (tu == 3'd3) : (h_scrive && h_sp == 2'd1);
  wire [15:0] m_wa = attivo ? st_chi[U] : {1'b0, h_off[14:0]};
  wire [15:0] m_wd = attivo ? vu[15:0] : h_wd[15:0];
  wire [15:0] m_ra = attivo ? ind : {1'b0, h_off[14:0]};
  generate
    if (MEM) begin : g_mem
      logic [63:0] mem_riga;
      logic [1:0]  mem_quarto;
      logic        mem_oltre;
      always_ff @(posedge clk) begin
        for (int q = 0; q < 4; q++) if (m_we && m_wa < 16'(W) && m_wa[1:0] == 2'(q)) mem[m_wa[2 +: RB]][16*q +: 16] <= m_wd;
        mem_riga <= mem[m_ra[2 +: RB]];
        mem_quarto <= m_ra[1:0];
        mem_oltre <= m_ra >= 16'(W);
      end
      // the word is chosen after the memory. LLD and LST in flight on the same word are forbidden (ISA 2.4), on the same row they are not:
      // the quarters that are not being written come out right whichever port the URAM serves first
      assign mem_q = mem_oltre ? 16'd0 : mem_riga[16*mem_quarto +: 16];
    end else begin : g_senza
      assign mem_q = 16'd0;
    end
  endgenerate

  // cassetta: scrive la consegna (o l'host da fermo), legge XRCV (o l'host da fermo)
  wire h_cas = h_sp == 2'd3 && h_off[17:12] == 6'd2 && {1'b0, h_off[11:0]} < 13'(2 * CP);   // 8.192 ..
  wire          k_we = attivo ? cw_v : (h_scrive && h_cas);
  wire [CB-1:0] k_wa = attivo ? cw_a[CB-1:0] : h_off[CB-1:0];
  wire [CB-1:0] k_ra = attivo ? {s1_imm[5 +: CB-1], s1_par} : h_off[CB-1:0];
  always_ff @(posedge clk) begin
    if (k_we) cas[k_wa] <= attivo ? cw_d : h_wd[15:0];
    cas_q <= cas[k_ra];
  end

  // coda degli XSEND: scritta all'ultimo stadio, letta in anticipo (x_testa vale dal secondo ciclo dopo la scrittura)
  (* ram_style = "distributed" *) logic [15:0] xf [0:XF-1];     // nelle LUT: una Block RAM intera per 512 posti da 16 bit sarebbe quasi vuota
  logic [XB:0] x_w, x_r;
  wire         x_we = attivo && tu == 3'd5;
  wire [XB:0]  x_rn = x_r + {{XB{1'b0}}, x_togli};
  always_ff @(posedge clk) begin
    if (x_we) xf[x_w[XB-1:0]] <= vu[15:0];
    x_testa <= xf[x_rn[XB-1:0]];
    if (prep_inizio) begin x_w <= '0; x_r <= '0; end
    else begin
      x_w <= x_w + {{XB{1'b0}}, x_we};
      x_r <= x_rn;
    end
  end
  assign e_piena = x_we && (x_w - x_r) == (XB+1)'(XF);
  assign e_secca = x_togli && x_w == x_r;

  // uscita verso la rete: registrata alla fine di t+L-1, vista dalla rete al ciclo t+L
  always_ff @(posedge clk) begin
    inj_v <= attivo && tu == 3'd4;
    inj_dst <= st_chi[U][10:0];
    inj_rd <= st_rd[U];
    inj_val <= vu[15:0];
    lane_v <= attivo && tu == 3'd7;
    lane_port <= st_chi[U][2:0];
  end

  // ---------------------------------------------------------------- controllo: scritto e letto dall'host
  always_ff @(posedge clk) begin
    if (h_scrive && h_sp == 2'd3) begin
      if (h_off == 18'd32) plen <= h_wd[PB:0];
      else if (h_off == 18'd33) rd_doppi <= h_wd[11:0];
    end
  end
  logic [1:0]  q_sp;
  logic        q_cas, q_high;
  logic [63:0] q_ctl;
  always_ff @(posedge clk) begin
    q_sp <= h_sp;
    q_cas <= h_cas;
    q_high <= SPLIT && h_off[17];
    if (h_off[17:5] == 0) q_ctl <= {48'b0, tab_rd};
    else if (h_off == 18'd32) q_ctl <= 64'(plen);
    else if (h_off == 18'd33) q_ctl <= 64'(rd_doppi);
    else if (h_off == 18'd34) q_ctl <= MEM ? 64'(W) : '0;
    else q_ctl <= '0;
  end
  always_comb begin
    unique case (q_sp)
      2'd0: h_rd = {47'b0, rd0};
      2'd1: h_rd = {48'b0, mem_q};
      2'd2: h_rd = (SPLIT && q_high) ? 64'(im_q >> 64) : im_q[63:0];
      default: h_rd = q_cas ? {48'b0, cas_q} : q_ctl;
    endcase
  end

  // traccia: i segnali veri di scrittura
  assign t_wep = wep && attivo; assign t_wap = wap; assign t_wdp = wdp;
  assign t_wen = wen && attivo; assign t_wan = wan; assign t_wdn = wdn;
  assign t_mwe = m_we && attivo; assign t_mwa = m_wa[14:0]; assign t_mwd = m_wd;
  assign t_xwe = x_we; assign t_xval = vu[15:0];

  initial begin
    if (L < 3) $fatal(1, "fnx4_core: L = %0d, serve L >= 3", L);
  end
endmodule
