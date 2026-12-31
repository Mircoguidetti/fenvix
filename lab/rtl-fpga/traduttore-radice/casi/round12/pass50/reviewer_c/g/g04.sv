// internal tri-state bus with 4 drivers, bus keeper style, gates written as primitives, supply nets, decoder in gates
module g04 (input clk, input [1:0] s, input en, input [3:0][7:0] d, output reg [7:0] q, output o, z1); tri [7:0] bus; wire [3:0] dn, sel; supply1 vdd; supply0 vss; wire n0, n1;
  not (n0, s[0]), (n1, s[1]); and a0 (sel[0], n1, n0, en), a1 (sel[1], n1, s[0], en), a2 (sel[2], s[1], n0, en), a3 (sel[3], s[1], s[0], en); genvar i; generate for (i = 0; i < 4; i = i + 1) begin : t bufif1 b [7:0] (bus, d[i], sel[i]); end endgenerate assign bus = en ? 8'bz : {8{vss}};
  always @(posedge clk) q <= bus; xor (o, bus[0], bus[1], bus[7], vdd); nor #(0) (z1, s[0], s[1], vss); endmodule
