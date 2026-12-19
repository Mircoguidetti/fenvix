// Prova della frequenza della corsia (passo 5 di docs/rtl-fpga/corsia-calendario/registri/PIANO.md, 19/12/2026):
// involucro nostro attorno a corsia.v (usato così com'è). Registra tutti gli ingressi (nel core vero arrivano dalla
// memoria di programma e dagli incroci, già in registro), così i percorsi misurati da Vivado vanno da registro a
// registro; le uscite di corsia.v sono già registri.
module involucro_corsia #(parameter S = 8, A = 8, NCOP = 4, LF = 2) (
  input clk,
  input [S-1:0] v, input [S*5-1:0] op, input [S*12-1:0] rd, fa, fb, fc, fd, input [S*5-1:0] ff,
  input [A-1:0] av, input [A*8-1:0] aa, input [A*17-1:0] ad,
  input host_we, input [11:0] host_a, input [16:0] host_d, input lut_we, input [4:0] lut_a, input [15:0] lut_d,
  output [S-1:0] wv, output [S*12-1:0] wa, output [S*17-1:0] wd,
  output [S-1:0] sv, output [S*17-1:0] sd, output [S*12-1:0] sdst);
  reg [S-1:0] v_r; reg [S*5-1:0] op_r, ff_r; reg [S*12-1:0] rd_r, fa_r, fb_r, fc_r, fd_r;
  reg [A-1:0] av_r; reg [A*8-1:0] aa_r; reg [A*17-1:0] ad_r;
  reg host_we_r, lut_we_r; reg [11:0] host_a_r; reg [16:0] host_d_r; reg [4:0] lut_a_r; reg [15:0] lut_d_r;
  always @(posedge clk) begin
    v_r <= v; op_r <= op; ff_r <= ff; rd_r <= rd; fa_r <= fa; fb_r <= fb; fc_r <= fc; fd_r <= fd;
    av_r <= av; aa_r <= aa; ad_r <= ad;
    host_we_r <= host_we; host_a_r <= host_a; host_d_r <= host_d; lut_we_r <= lut_we; lut_a_r <= lut_a; lut_d_r <= lut_d;
  end
  corsia #(.S(S), .A(A), .NCOP(NCOP), .LF(LF)) u (.clk(clk), .v(v_r), .op(op_r), .rd(rd_r), .fa(fa_r), .fb(fb_r),
    .fc(fc_r), .fd(fd_r), .ff(ff_r), .av(av_r), .aa(aa_r), .ad(ad_r), .host_we(host_we_r), .host_a(host_a_r),
    .host_d(host_d_r), .lut_we(lut_we_r), .lut_a(lut_a_r), .lut_d(lut_d_r), .wv(wv), .wa(wa), .wd(wd), .sv(sv),
    .sd(sd), .sdst(sdst));
endmodule
