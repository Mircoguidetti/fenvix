//C clk=4,clk2=6@2,clk3=8@3
module g8_918(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [5:0] o);
 reg s0;
 wire s1;
 reg s2;
 reg s3;
 reg s4;
 wire s5;
 always @(posedge clk) s0 <= ~s0;
 always @(edge s1) if (clk3) s2 = (a & s5); else s2 = (s3 == rst_n);
 always @(posedge a or negedge rst_n) if (!rst_n) s3 = (~s0 & clk); else s3 = ~d[2];
 always @* if (~clk & ~a) s4 = d[1];
 assign s1 = {1{clk2 ^ b}};
 assign s5 = {1{clk ^ ~b}};
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
