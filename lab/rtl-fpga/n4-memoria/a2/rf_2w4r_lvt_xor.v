// N4, prova A2 (aggiunta dopo il giro 1 di revisione: controprova del revisore gstack). Uguale a rf_2w4r_lvt.v
// (8 copie in BRAM, 2 scritture, 4 letture), ma la tabella "chi ha scritto per ultimo" usa il metodo XOR di LaForest e
// Steffan: due tabelle da 2.048 bit, t0 scritta solo dalla pipeline e t1 solo dalla rete; il banco giusto è t0 ^ t1.
// Ogni tabella ha 1 scrittura, quindi Yosys la mette in LUTRAM (RAM64M8) invece che in flip-flop.
module copia_1r1w #(parameter A = 11, parameter D = 17) (
  input clk, input we, input [A-1:0] wa, input [D-1:0] wd, input [A-1:0] ra, output reg [D-1:0] rd);
  reg [D-1:0] m [0:(1<<A)-1];
  always @(posedge clk) begin
    if (we) m[wa] <= wd;
    rd <= m[ra];
  end
endmodule

module rf_2w4r_lvt_xor (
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
  reg t0 [0:2047];
  reg t1 [0:2047];
  integer i;
  initial for (i = 0; i < 2048; i = i + 1) begin t0[i] = 1'b0; t1[i] = 1'b0; end
  reg s0, s1, s2, s3;
  always @(posedge clk) begin
    if (wep) t0[wap] <= t1[wap];          // pipeline: dopo, t0 ^ t1 = 0
    if (wen) t1[wan] <= ~t0[wan];         // rete: dopo, t0 ^ t1 = 1
    s0 <= t0[ra0] ^ t1[ra0]; s1 <= t0[ra1] ^ t1[ra1];
    s2 <= t0[ra2] ^ t1[ra2]; s3 <= t0[ra3] ^ t1[ra3];
  end
  assign rd0 = s0 ? n0 : p0;
  assign rd1 = s1 ? n1 : p1;
  assign rd2 = s2 ? n2 : p2;
  assign rd3 = s3 ? n3 : p3;
endmodule
