//C clk=2
module g5_143(input clk, input rst_n, input a, input b, input [2:0] d, output [2:0] o);
 reg s0 = 0;
 wire s1;
 wire s2;
 always @(posedge s1 or negedge s0) if (!s0) s0 <= 1; else if (~s2) s0 <= d[0]; else s0 <= (s2 ^ ~s1);
 assign s2 = (b ^ s1);
 assign s1 = ~b;
 assign o = {s0, s1, s2};
endmodule
