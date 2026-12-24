//C clk=4,clk2=6@1,clk3=2
module g8_808(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [3:0] o);
 reg s0 = 1;
 reg s1 = 0;
 wire [1:0] s2;
 always @(posedge clk3 or negedge rst_n) if (!rst_n) s1 = (~s0 == d[1]); else if (s1) s1 = ~s1;
 assign s2 = s0 + rst_n;
 always @(posedge clk3 or negedge rst_n) if (!rst_n) s0 = 1; else s0 = ~s0;
 assign o = {s0, s1, s2};
endmodule
