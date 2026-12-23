// Banco di prova: le parole da 72 bit di ../corsia-v4.csv entrano in corsia.v (usato da fuori, non cambiato) solo con fili: ogni ingresso è un pezzo
// fisso della parola. Se passa, fra la memoria di programma e il circuito già provato non serve logica.
// Una riga di stimoli.hex per ciclo, scritta da prove.py: 8 × {parola, valido}, 8 arrivi, scrittura dell'host, tabella delle funzioni.
// Uscite: W ciclo posto registro valore, e S ciclo posto core registro valore (il registro di arrivo di un SEND esce su `wa`).
// +guasto=G sposta di un bit il campo G (0 op, 1 rd, 2 a, 3 b, 4 c, 5 d, 6 f): la prova deve accorgersene.
module tb_parole;
  parameter N = 600;
  localparam S = 8, WS = 73, WA = 26, W = S * WS + S * WA + 52;
  reg clk = 0;
  reg [W-1:0] stim [0:N-1];
  reg [W-1:0] r;
  reg [72:0] p;                         // parola con uno zero sotto, per i guasti
  reg [S-1:0] v; reg [S*5-1:0] op, ff; reg [S*12-1:0] rd, fa, fb, fc, fd;
  reg [S-1:0] av; reg [S*8-1:0] aa; reg [S*17-1:0] ad;
  reg host_we, lut_we; reg [11:0] host_a; reg [16:0] host_d; reg [4:0] lut_a; reg [15:0] lut_d;
  wire [S-1:0] wv, sv; wire [S*12-1:0] wa, sdst; wire [S*17-1:0] wd, sd;
  corsia #(.S(8), .A(8), .NCOP(4), .LF(4)) dut (.clk(clk), .v(v), .op(op), .rd(rd), .fa(fa), .fb(fb), .fc(fc), .fd(fd), .ff(ff),
    .av(av), .aa(aa), .ad(ad), .host_we(host_we), .host_a(host_a), .host_d(host_d), .lut_we(lut_we), .lut_a(lut_a), .lut_d(lut_d),
    .wv(wv), .wa(wa), .wd(wd), .sv(sv), .sd(sd), .sdst(sdst));
  integer t, s, f, g;
  initial begin
    if (!$value$plusargs("guasto=%d", g)) g = -1;
    $readmemh("stimoli.hex", stim);
    f = $fopen("uscite.txt", "w");
    for (t = 0; t < N; t = t + 1) begin
      r = stim[t];
      for (s = 0; s < S; s = s + 1) begin
        v[s] = r[s*WS];
        p = {r[s*WS+1 +: 72], 1'b0};    // il bit i della parola è p[i+1]
        op[s*5 +: 5]   = p[68 - (g == 0) +: 5];
        rd[s*12 +: 12] = p[56 - (g == 1) +: 12];
        fa[s*12 +: 12] = p[44 - (g == 2) +: 12];
        fb[s*12 +: 12] = p[32 - (g == 3) +: 12];
        fc[s*12 +: 12] = p[20 - (g == 4) +: 12];
        fd[s*12 +: 12] = p[8 - (g == 5) +: 12];
        ff[s*5 +: 5]   = p[3 - (g == 6) +: 5];
        {ad[s*17 +: 17], aa[s*8 +: 8], av[s]} = r[S*WS + s*WA +: WA];
      end
      {lut_d, lut_a, lut_we, host_d, host_a, host_we} = r[S*WS + S*WA +: 52];
      #1 clk = 1;
      #1 clk = 0;
      for (s = 0; s < S; s = s + 1) begin
        if (wv[s]) $fwrite(f, "W %0d %0d %0d %0d\n", t, s, wa[s*12 +: 12], wd[s*17 +: 17]);
        if (sv[s]) $fwrite(f, "S %0d %0d %0d %0d %0d\n", t, s, sdst[s*12 +: 12], wa[s*12 +: 12], sd[s*17 +: 17]);
      end
    end
    $fclose(f);
    $finish;
  end
endmodule
