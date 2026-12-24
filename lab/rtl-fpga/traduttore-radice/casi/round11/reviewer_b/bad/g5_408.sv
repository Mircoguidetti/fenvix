//C clk=2
module g5_408(input clk, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg s0 = 1;
 reg s1;
 reg s2;
 reg s3;
 wire [1:0] s4;
 reg s5;
 reg s6;
 wire s7;
 reg s8;
 always @(posedge clk iff s7) s6 <= (s5 ^ ~d[2]); always @(posedge clk) if ((s1 && s5)) s6 <= ~s6;
 always @(negedge s7) s0 <= ~s0;
 always @* if (~clk) s3 = s2;
 always @(posedge clk) s2 <= ~s2;
 assign s4 = {b, rst_n};
 always @(posedge s1) if (d[1]) s8 = (s3 ^ s0);
 always @* if (clk) s1 = d[1];
 always @(b) s5 = s1;
 assign s7 = {1{clk ^ rst_n}};
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
