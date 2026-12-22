// ALU del core v4: è quella della fase 3, copiata uguale da `fase3/rtl/fnx_core.sv` (lì è un blocco dentro il core).
// Il testo fra i due segni non si cambia qui: `caso_alu` in `prove4.py` lo confronta con la fase 3 e fallisce se è diverso.
// La tabella delle funzioni sta qui dentro, come nella fase 3: passata intera da una porta diventerebbe 512 registri per core
// invece di LUTRAM (Yosys, `docs/rtl-fpga/core-v4/gstack/09`).
// Se la sintesi trova l'ALU lenta, si corregge nella fase 3 e si ricopia il blocco.
module fnx4_alu (
  input  logic        clk,
  // tabella delle funzioni: scritta e riletta dall'host
  input  logic        tab_we,
  input  logic [4:0]  tab_a,
  input  logic [15:0] tab_wd,
  output logic [15:0] tab_rd,
  input  logic [4:0]  s1_op,
  input  logic [15:0] s1_imm,
  input  logic [3:0]  s1_k, s1_k2,
  input  logic [4:0]  s1_lo, s1_w, s1_f,
  /* verilator lint_off UNUSEDSIGNAL */
  input  logic [16:0] rd0, rd1, rd2, rd3,
  /* verilator lint_on UNUSEDSIGNAL */
  output logic [16:0] ris                 // {riporto, valore}; per una LST il valore di b lo prende il core
);
  localparam logic [4:0] SET = 1, ADD = 2, ADDC = 3, SUB = 4, SUBB = 5, GETC = 6, MUL = 7, MULH = 8,
    AND_ = 9, OR_ = 10, XOR_ = 11, SHL = 12, SHR = 13, SRA = 14, FSHR = 15, SLICE = 16, SEQ = 17, SLTU = 18,
    SLTS = 19, MUX = 20, LUT = 30;
  logic [15:0] tab [0:31];
  always_ff @(posedge clk) if (tab_we) tab[tab_a] <= tab_wd;
  assign tab_rd = tab[tab_a];
  // --- inizio copia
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
  // --- fine copia
  assign ris = alu;
endmodule
