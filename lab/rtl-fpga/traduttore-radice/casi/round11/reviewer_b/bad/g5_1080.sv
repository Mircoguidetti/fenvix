//C clk=2
module g5_1080(input clk, input rst_n, input a, input b, input [2:0] d, output [13:0] o);
 reg s0 = 0;
 wire s1;
 reg [1:0] s2 = 0;
 reg [2:0] s3 = 7;
 reg [1:0] s4 = 0;
 wire s5;
 reg s6 = 0;
 reg [2:0] s7 = 1;
 assign s1 = ~a;
 always @(posedge clk or negedge s0) if (!s0) s0 = 1; else s0 = ~s0;
 always @(posedge s6) if (!s6) s7 <= 0; else if (~a) s7 <= s7 + 1;
 always @(posedge clk) begin s6 = s5; s6 = ~s4[1]; end always @(posedge clk) if ((s1 ^ s2[1])) s6 = (rst_n & ~b);
 always @(posedge clk or negedge rst_n) if (!rst_n) s4 <= 0; else s4 <= {s1, b};
 always @(posedge b) if (!rst_n) s2 = 0; else s2 = s2 + 1; always @(posedge b) if (s3[2]) s2 = {~rst_n, rst_n};
 always @(posedge s7[2]) if (!rst_n) s3 = 0; else s3 = {~s1, s3[0], s0};
 assign s5 = {1{clk ^ d[0]}};
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
