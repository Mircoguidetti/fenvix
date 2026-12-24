//C clk=2,clk2=6@2
module g5_123(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [11:0] o);
 reg s0;
 reg s1 = 1;
 reg s2;
 reg s3 = 1;
 wire [1:0] s4;
 reg s5 = 1;
 reg s6 = 0;
 reg s7;
 wire [2:0] s8;
 assign s8 = {s4[1], s5, s7};
 always @(negedge s5) if (!s3) s0 <= 0; else s0 <= ~s0;
 always @(posedge s4[0]) s3 <= ~s3;
 always @(negedge s7 or negedge s0) if (!s0) s2 = s6; else s2 = (s0 ^ s1);
 assign s4 = {2{clk2 ^ s1}};
 always @* if (clk & s5) s7 = ~a;
 always @(posedge clk2 or posedge s7) if (s7) s5 = 1; else s5 = ~s5;
 always @(posedge clk2 iff b) if (b) s1 = (s1 == ~s5); else s1 = (~s4[0] && s2);
 always @(posedge s5) s6 <= (s0 ^ s3);
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
