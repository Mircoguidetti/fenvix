//C clk=2
module g5_113(input clk, input rst_n, input a, input b, input [2:0] d, output [13:0] o);
 reg s0;
 reg [1:0] s1;
 wire s2;
 reg s3 = 1;
 reg [2:0] s4 = 0;
 wire s5;
 reg s6;
 reg s7;
 wire [2:0] s8;
 always @(posedge s4[2]) if (s8[1]) s7 <= s2; always @(posedge s4[2]) if (~rst_n) s7 <= s4[1];
 always @(posedge clk) s1 = s4;
 assign s2 = b;
 always @(posedge clk or negedge s6) if (!s6) s0 = 0; else if (s5) s0 = s0; else s0 = (b ^ s1[0]);
 assign s5 = ~rst_n;
 always @(posedge clk) if (!s0) s4 <= 0; else s4 <= s4 + 1;
 always @(b) s6 = (~rst_n == ~rst_n);
 assign s8 = {3{clk & s7}};
 always @(posedge clk) if (!rst_n) s3 <= 0; else if (s3) s3 <= ~s3; else s3 <= s5;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
