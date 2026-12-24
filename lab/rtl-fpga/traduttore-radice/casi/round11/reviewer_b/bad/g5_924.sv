//C clk=2,clk2=2
module g5_924(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [4:0] o);
 reg [2:0] s0 = 5;
 wire s1;
 wire s2;
 always @(posedge s2) s0 <= s0 + 1;
 assign s2 = ~a;
 assign s1 = clk;
 assign o = {s0, s1, s2};
endmodule
