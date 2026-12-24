//C clk=2
module g5_153(input clk, input rst_n, input a, input b, input [2:0] d, output [14:0] o);
 reg s0 = 1;
 wire s1;
 wire [2:0] s2;
 reg [2:0] s3 = 3;
 reg [1:0] s4;
 reg [2:0] s5;
 reg s6 = 1;
 wire s7;
 always @(a) s5 = rst_n ^ rst_n;
 assign s7 = {1{clk | s5[1]}};
 assign s1 = {1{clk | s0}};
 always @(posedge s4[1]) if ((~s7 ^ d[2])) s3 = b ^ a; else s3 = s2 + rst_n;
 always @(posedge s7 or negedge s0) if (!s0) s6 <= 0; else if ((a & s7)) s6 <= ~s6; else s6 <= ~s7;
 always @* if (clk & s3[2]) s4 = s2 - s0;
 assign s2 = {~s0, a, ~a};
 always @(posedge clk or negedge rst_n) if (!rst_n) s0 <= 0; else s0 <= (~s1 | rst_n);
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
