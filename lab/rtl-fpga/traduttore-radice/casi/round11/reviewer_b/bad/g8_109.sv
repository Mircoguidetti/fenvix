//C clk=4@1,clk2=10@3,clk3=10@4
module g8_109(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [5:0] o);
 reg s0 = 0;
 wire s1;
 wire s2;
 reg [2:0] s3;
 always @(posedge clk3 iff s0) s3 = {s1, ~s0, a};
 always @(posedge clk3 or negedge rst_n) if (!rst_n) s0 = s0; else if ((~s2 ^ ~s0)) s0 = ~s0; else s0 = (b == ~b);
 assign s2 = {1{clk3 | d[2]}};
 assign s1 = a;
 assign o = {s0, s1, s2, s3};
endmodule
