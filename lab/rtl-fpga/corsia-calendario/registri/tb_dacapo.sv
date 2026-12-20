// Banco di prova di corsia.v per la prova da capo a fondo (Verilator --binary): come tb_corsia.sv, e in più scrive
// gli operandi di ogni porta a ogni ciclo (registri opnd di corsia.v, presi dopo il fronte: con Lf 2 sono le letture
// del ciclo, con Lf 4 quelle del ciclo prima; prova_da_capo.py sceglie quelle delle istruzioni emesse). Gli stimoli li scrive prova_da_capo.py, che fa anche il confronto.
module tb_dacapo;
  parameter S = 8, A = 8, NCOP = 4, LF = 2, N = 400;
  localparam WS = 1 + 5 + 12 * 5 + 5, WA = 1 + 8 + 17, W = S * WS + A * WA + 30 + 22;
  reg clk = 0;
  reg [W-1:0] stim [0:N-1];
  reg [W-1:0] r;
  reg [S-1:0] v; reg [S*5-1:0] op, ff; reg [S*12-1:0] rd, fa, fb, fc, fd;
  reg [A-1:0] av; reg [A*8-1:0] aa; reg [A*17-1:0] ad;
  reg host_we, lut_we; reg [11:0] host_a; reg [16:0] host_d; reg [4:0] lut_a; reg [15:0] lut_d;
  wire [S-1:0] wv, sv; wire [S*12-1:0] wa, sdst; wire [S*17-1:0] wd, sd;
  corsia #(.S(S), .A(A), .NCOP(NCOP), .LF(LF)) dut (.clk(clk), .v(v), .op(op), .rd(rd), .fa(fa), .fb(fb), .fc(fc),
    .fd(fd), .ff(ff), .av(av), .aa(aa), .ad(ad), .host_we(host_we), .host_a(host_a), .host_d(host_d),
    .lut_we(lut_we), .lut_a(lut_a), .lut_d(lut_d), .wv(wv), .wa(wa), .wd(wd), .sv(sv), .sd(sd), .sdst(sdst));
  integer t, s, j, f, o;
  initial begin
    $readmemh("stimoli.hex", stim);
    f = $fopen("uscite.txt", "w");
    for (t = 0; t < N; t = t + 1) begin
      r = stim[t];
      for (s = 0; s < S; s = s + 1) begin
        o = s * WS;
        v[s] = r[o]; op[s*5 +: 5] = r[o+1 +: 5]; rd[s*12 +: 12] = r[o+6 +: 12]; fa[s*12 +: 12] = r[o+18 +: 12];
        fb[s*12 +: 12] = r[o+30 +: 12]; fc[s*12 +: 12] = r[o+42 +: 12]; fd[s*12 +: 12] = r[o+54 +: 12];
        ff[s*5 +: 5] = r[o+66 +: 5];
      end
      for (j = 0; j < A; j = j + 1) begin
        o = S * WS + j * WA;
        av[j] = r[o]; aa[j*8 +: 8] = r[o+1 +: 8]; ad[j*17 +: 17] = r[o+9 +: 17];
      end
      o = S * WS + A * WA;
      host_we = r[o]; host_a = r[o+1 +: 12]; host_d = r[o+13 +: 17];
      lut_we = r[o+30]; lut_a = r[o+31 +: 5]; lut_d = r[o+36 +: 16];
      #1 clk = 1;
      #1 clk = 0;
      for (s = 0; s < S; s = s + 1)
        for (j = 0; j < 4; j = j + 1) $fwrite(f, "R %0d %0d 0 %0d\n", t, s * 4 + j, dut.opnd[s * 4 + j]);
      for (s = 0; s < S; s = s + 1) begin
        if (wv[s]) $fwrite(f, "W %0d %0d %0d %0d\n", t, s, wa[s*12 +: 12], wd[s*17 +: 17]);
        if (sv[s]) $fwrite(f, "S %0d %0d %0d %0d\n", t, s, sdst[s*12 +: 12], sd[s*17 +: 17]);
      end
    end
    $fclose(f);
    $finish;
  end
endmodule
