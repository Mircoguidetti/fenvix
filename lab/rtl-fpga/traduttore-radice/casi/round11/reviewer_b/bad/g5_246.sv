//C clk=2
module g5_246(input clk, input rst_n, input a, input b, input [2:0] d, output [4:0] o);
 reg [2:0] s0 = 2;
 reg s1 = 1;
 wire s2;
 always @(posedge s2) if (!rst_n) s0 <= 0; else if ((d[2] & ~b)) s0 <= s0 + 1;
 always @(negedge clk iff s1) if (~s2) s1 = ~s1;
 assign s2 = s1;
 assign o = {s0, s1, s2};
endmodule
