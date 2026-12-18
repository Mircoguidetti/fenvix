// N4, prova A2: banco dei registri con 2 scritture per ciclo ma diviso in due metà (proposta del revisore del piano,
// chiede una regola nuova nel contratto): i registri 0-1.023 li scrive solo la pipeline, i registri 1.024-2.047 solo
// l'arrivo di un SEND dalla rete. Ogni metà ha 4 copie da 1 lettura e 1 scrittura (1.024 × 17 bit); il bit 10
// dell'indirizzo di lettura sceglie la metà.
module copia_1r1w #(parameter A = 10, parameter D = 17) (
  input clk, input we, input [A-1:0] wa, input [D-1:0] wd, input [A-1:0] ra, output reg [D-1:0] rd);
  reg [D-1:0] m [0:(1<<A)-1];
  always @(posedge clk) begin
    if (we) m[wa] <= wd;
    rd <= m[ra];
  end
endmodule

module rf_2w4r_diviso (
  input clk,
  input wep, input [9:0] wap, input [16:0] wdp,   // pipeline: registri 0-1.023
  input wen, input [9:0] wan, input [16:0] wdn,   // rete: registri 1.024-2.047
  input [10:0] ra0, ra1, ra2, ra3, output [16:0] rd0, rd1, rd2, rd3);
  wire [16:0] p0, p1, p2, p3, n0, n1, n2, n3;
  copia_1r1w cp0 (clk, wep, wap, wdp, ra0[9:0], p0);
  copia_1r1w cp1 (clk, wep, wap, wdp, ra1[9:0], p1);
  copia_1r1w cp2 (clk, wep, wap, wdp, ra2[9:0], p2);
  copia_1r1w cp3 (clk, wep, wap, wdp, ra3[9:0], p3);
  copia_1r1w cn0 (clk, wen, wan, wdn, ra0[9:0], n0);
  copia_1r1w cn1 (clk, wen, wan, wdn, ra1[9:0], n1);
  copia_1r1w cn2 (clk, wen, wan, wdn, ra2[9:0], n2);
  copia_1r1w cn3 (clk, wen, wan, wdn, ra3[9:0], n3);
  reg s0, s1, s2, s3;
  always @(posedge clk) begin s0 <= ra0[10]; s1 <= ra1[10]; s2 <= ra2[10]; s3 <= ra3[10]; end
  assign rd0 = s0 ? n0 : p0;
  assign rd1 = s1 ? n1 : p1;
  assign rd2 = s2 ? n2 : p2;
  assign rd3 = s3 ? n3 : p3;
endmodule
