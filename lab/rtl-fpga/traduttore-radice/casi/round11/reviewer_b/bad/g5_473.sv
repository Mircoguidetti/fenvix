//C clk=2,clk2=2
module g5_473(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [15:0] o);
 reg [2:0] s0;
 wire [1:0] s1;
 wire s2;
 reg [1:0] s3;
 wire [2:0] s4;
 reg s5;
 wire s6;
 reg [1:0] s7;
 reg s8 = 0;
 assign s2 = d[1];
 always @(posedge clk2) if (!s8) s8 = 0; else if ((d[0] & s6)) s8 = s5; else s8 = (s7[0] ^ s4[1]); always @(posedge clk2) if (~s6) s8 = (~s3[0] & ~b);
 always @(posedge clk2 iff (~a | s3[0])) if (rst_n) s0 = s4;
 always @(s4 or s5) s7 = s4;
 always @(negedge a iff (s2 | s7[1])) if ((~rst_n == ~s6)) s5 = s3[0]; always @(posedge clk2) if (s4[2]) s5 = s8;
 assign s1 = {2{clk & a}};
 assign s6 = d[1];
 assign s4 = {3{clk2 & a}};
 always @(posedge clk2 or negedge s5) if (!s5) s3 <= s0; else if ((s5 | s5)) s3 <= s5 ^ s7; else s3 <= s2 | b;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
