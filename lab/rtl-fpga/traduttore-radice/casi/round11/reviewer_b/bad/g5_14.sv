//C clk=2
module g5_14(input clk, input rst_n, input a, input b, input [2:0] d, output [14:0] o);
 reg s0;
 wire [1:0] s1;
 reg s2;
 reg [1:0] s3;
 reg s4;
 reg s5;
 wire [2:0] s6;
 reg [1:0] s7 = 1;
 wire [1:0] s8;
 assign s8 = {2{clk & s7[1]}};
 always @(posedge s3[0] or negedge s5) if (!s5) s7 <= 3; else if ((rst_n && s4)) s7 <= s1;
 assign s6 = {~d[1], ~s1[0], ~s4};
 always @(posedge s5) s2 = ~s2; always @(posedge clk) if (~s7[1]) s2 = s5;
 assign s1 = d;
 always @* if ((b && ~b)) s3 = d - a;
 always @(s0 or d) s4 = ~d[0];
 always @(posedge s2) if (!s0) s0 <= 0; else s0 <= ~s0; always @(posedge b) if (~s3[1]) s0 <= (s4 && s7[1]);
 always @(s0 or rst_n) s5 = (~rst_n & ~s0);
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
