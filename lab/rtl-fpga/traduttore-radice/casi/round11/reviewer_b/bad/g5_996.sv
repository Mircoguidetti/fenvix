//C clk=2,clk2=4
module g5_996(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [7:0] o);
 reg [2:0] s0;
 reg s1;
 reg s2;
 reg [2:0] s3;
 always @(rst_n or s1) s2 = s1;
 always @(posedge clk2 or posedge s2) if (s2) s0 = 4; else s0 = s0 + 1;
 always @(s1) s3 = {b, ~s1, b};
 always @(b) s1 = (a == a);
 assign o = {s0, s1, s2, s3};
endmodule
