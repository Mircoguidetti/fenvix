//C clk=2,clk2=4@1
module g5_715(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg [1:0] s0;
 wire s1;
 reg s2 = 0;
 reg s3;
 reg s4;
 wire s5;
 reg [2:0] s6 = 6;
 always @(posedge clk iff (rst_n | s0[1])) s2 = ~s5;
 always @(s1 or a) s3 = (a | ~a);
 always @(posedge s2) s0 = {s4, rst_n};
 always @(posedge s1 iff (s4 | s2)) if (s6[1]) s4 = s1; else s4 = ~a; always @(posedge s1) if (b) s4 = s2;
 assign s5 = ~s2;
 assign s1 = (b == ~d[1]);
 always @(posedge s5) s6 = rst_n | s1;
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
