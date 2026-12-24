//C clk=2
module g5_70(input clk, input rst_n, input a, input b, input [2:0] d, output [12:0] o);
 reg [2:0] s0 = 0;
 wire s1;
 reg [2:0] s2;
 reg [1:0] s3;
 reg s4 = 1;
 reg [2:0] s5 = 5;
 always @* if (~clk & b) s3 = {rst_n, d[2]};
 always @(posedge clk) s0 <= {s5[1], ~s1, s2[2]};
 always @(negedge s2[0]) s2 <= s3 ^ d;
 assign s1 = ~rst_n;
 always @(negedge s4 or posedge s1) if (s1) s4 = 0; else s4 = rst_n;
 always @(negedge clk) s5 = s5 + 1;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
