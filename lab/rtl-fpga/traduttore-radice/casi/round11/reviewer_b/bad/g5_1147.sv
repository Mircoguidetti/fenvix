//C clk=2,clk2=4@1
module g5_1147(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [10:0] o);
 reg s0;
 reg s1 = 1;
 reg [2:0] s2 = 6;
 reg [2:0] s3 = 5;
 reg s4;
 wire [1:0] s5;
 always @(posedge a) s4 <= b;
 always @(posedge clk iff (rst_n == s0)) if ((s1 ^ a)) s2 = s2 + 1; else s2 = d; always @(posedge clk) if (s4) s2 = {b, s0, b};
 always @(posedge s5[0]) if ((s1 ^ s3[0])) s0 = s2[1]; else s0 = (s5[1] ^ d[2]);
 always @(posedge clk2) s3 <= s1 + s3;
 assign s5 = {rst_n, b};
 always @(negedge s2[2] or negedge s1) if (!s1) s1 <= (s3[1] & s2[1]); else s1 <= ~s1;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
