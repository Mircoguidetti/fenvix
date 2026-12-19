// Come rf_diviso_rete512.v, ma la parte della rete in LUTRAM (attributo ram_style): banco diviso con la parte della rete più piccola (misura per il contratto ISA v2): i registri 0-1535 li scrive
// solo la pipeline, i registri 1536-2.047 solo l'arrivo di un SEND. Parte della pipeline: 4 copie da 2.048 × 17
// (le voci alte non usate); parte della rete: 4 copie da 512 × 17. Lettura sincrona, come rf_2w4r_diviso.v di A2.
module copia_bram_512 #(parameter A = 11, parameter D = 17) (
  input clk, input we, input [A-1:0] wa, input [D-1:0] wd, input [A-1:0] ra, output reg [D-1:0] rd);
  reg [D-1:0] m [0:(1<<A)-1];
  always @(posedge clk) begin
    if (we) m[wa] <= wd;
    rd <= m[ra];
  end
endmodule

module copia_lr_512 #(parameter A = 11, parameter D = 17) (
  input clk, input we, input [A-1:0] wa, input [D-1:0] wd, input [A-1:0] ra, output reg [D-1:0] rd);
  (* ram_style = "distributed" *) reg [D-1:0] m [0:(1<<A)-1];
  always @(posedge clk) begin
    if (we) m[wa] <= wd;
    rd <= m[ra];
  end
endmodule

module rf_diviso_rete512_lutram (
  input clk,
  input wep, input [10:0] wap, input [16:0] wdp,   // pipeline: registri 0-1535
  input wen, input [8:0] wan, input [16:0] wdn,    // rete: registri 1536-2.047 (indirizzo meno 1536)
  input [10:0] ra0, ra1, ra2, ra3, output [16:0] rd0, rd1, rd2, rd3);
  wire [16:0] p0, p1, p2, p3, n0, n1, n2, n3;
  copia_bram_512 #(11) cp0 (clk, wep, wap, wdp, ra0, p0);
  copia_bram_512 #(11) cp1 (clk, wep, wap, wdp, ra1, p1);
  copia_bram_512 #(11) cp2 (clk, wep, wap, wdp, ra2, p2);
  copia_bram_512 #(11) cp3 (clk, wep, wap, wdp, ra3, p3);
  copia_lr_512 #(9) cn0 (clk, wen, wan, wdn, ra0[8:0], n0);
  copia_lr_512 #(9) cn1 (clk, wen, wan, wdn, ra1[8:0], n1);
  copia_lr_512 #(9) cn2 (clk, wen, wan, wdn, ra2[8:0], n2);
  copia_lr_512 #(9) cn3 (clk, wen, wan, wdn, ra3[8:0], n3);
  reg s0, s1, s2, s3;
  always @(posedge clk) begin
    s0 <= &ra0[10:9]; s1 <= &ra1[10:9]; s2 <= &ra2[10:9]; s3 <= &ra3[10:9];
  end
  assign rd0 = s0 ? n0 : p0;
  assign rd1 = s1 ? n1 : p1;
  assign rd2 = s2 ? n2 : p2;
  assign rd3 = s3 ? n3 : p3;
endmodule
