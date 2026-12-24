//C clk=2,clk2=6@1
module g4_602(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [5:0] o);
 reg s0;
 wire s1;
 reg s2 = 0;
 wire s3;
 wire s4;
 reg s5 = 1;
 always @(posedge clk2 or negedge rst_n) if (!rst_n) s0 <= 1; else s0 <= s4;
 always @(posedge s4) s5 <= b;
 assign s4 = s1;
 assign s1 = ~s0;
 assign s3 = rst_n;
 always @(negedge clk) s2 <= ~a;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
