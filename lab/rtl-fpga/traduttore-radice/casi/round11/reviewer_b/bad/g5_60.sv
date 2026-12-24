//C clk=2,clk2=10@3
module g5_60(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [6:0] o);
 reg s0;
 reg s1;
 wire s2;
 wire [1:0] s3;
 wire s4;
 wire s5;
 assign s5 = (rst_n | ~s0);
 assign s2 = (~s1 == a);
 always @(posedge s5) if (s2) s1 = ~s1; else s1 = (~s0 | s1);
 assign s3 = d;
 always @(posedge s2 or negedge s1) if (!s1) s0 <= 0; else if (s4) s0 <= s1; always @(posedge s2) if (s1) s0 <= s2;
 assign s4 = {1{clk & s1}};
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
