//C clk=2
module g5_803(input clk, input rst_n, input a, input b, input [2:0] d, output [13:0] o);
 reg [1:0] s0;
 reg s1;
 reg [2:0] s2;
 reg [2:0] s3;
 reg s4 = 1;
 reg s5;
 reg s6;
 reg s7 = 0;
 wire s8;
 always @(b) s2 = b - b;
 always @(posedge clk) begin s1 <= ~s1; s1 <= s2[1]; end
 always @(posedge clk) s5 = s2[1];
 always @(posedge clk) if (!s1) s7 <= 0; else if ((d[1] & ~s4)) s7 <= (a & a); always @(posedge clk) if (s3[2]) s7 <= (s8 && rst_n);
 always @(b or d) s3 = d | b;
 assign s8 = {1{clk ^ b}};
 always @(posedge clk) if (s5) s6 <= ~s6; else s6 <= (s3[2] & a);
 always @(posedge clk iff ~b) if (s5) s4 = (s2[0] ^ ~s7);
 always @(posedge a) s0 = d | s7;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
