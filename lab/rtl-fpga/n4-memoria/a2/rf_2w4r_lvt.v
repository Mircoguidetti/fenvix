// N4, prova A2: banco dei registri del core FNX-W come nel contratto v1 (ISA.md v1 §1 e §4 r. 123-124): 2.048 registri da
// 17 bit, 4 letture per ciclo, 2 scritture per ciclo (pipeline e arrivo di un SEND dalla rete, mai sullo stesso
// registro nello stesso ciclo). Metodo LVT ("chi ha scritto per ultimo"): un banco da 4 copie per ogni porta di
// scrittura, più una tabella da 2.048 bit (in flip-flop, 2 scritture e 4 letture) che dice quale banco ha il valore.
module copia_1r1w #(parameter A = 11, parameter D = 17) (
  input clk, input we, input [A-1:0] wa, input [D-1:0] wd, input [A-1:0] ra, output reg [D-1:0] rd);
  reg [D-1:0] m [0:(1<<A)-1];
  always @(posedge clk) begin
    if (we) m[wa] <= wd;
    rd <= m[ra];
  end
endmodule

module rf_2w4r_lvt (
  input clk,
  input wep, input [10:0] wap, input [16:0] wdp,   // pipeline
  input wen, input [10:0] wan, input [16:0] wdn,   // rete (SEND)
  input [10:0] ra0, ra1, ra2, ra3, output [16:0] rd0, rd1, rd2, rd3);
  wire [16:0] p0, p1, p2, p3, n0, n1, n2, n3;
  copia_1r1w cp0 (clk, wep, wap, wdp, ra0, p0);
  copia_1r1w cp1 (clk, wep, wap, wdp, ra1, p1);
  copia_1r1w cp2 (clk, wep, wap, wdp, ra2, p2);
  copia_1r1w cp3 (clk, wep, wap, wdp, ra3, p3);
  copia_1r1w cn0 (clk, wen, wan, wdn, ra0, n0);
  copia_1r1w cn1 (clk, wen, wan, wdn, ra1, n1);
  copia_1r1w cn2 (clk, wen, wan, wdn, ra2, n2);
  copia_1r1w cn3 (clk, wen, wan, wdn, ra3, n3);
  reg [2047:0] lvt;
  reg s0, s1, s2, s3;
  always @(posedge clk) begin
    if (wep) lvt[wap] <= 1'b0;
    if (wen) lvt[wan] <= 1'b1;
    s0 <= lvt[ra0]; s1 <= lvt[ra1]; s2 <= lvt[ra2]; s3 <= lvt[ra3];
  end
  assign rd0 = s0 ? n0 : p0;
  assign rd1 = s1 ? n1 : p1;
  assign rd2 = s2 ? n2 : p2;
  assign rd3 = s3 ? n3 : p3;
endmodule
