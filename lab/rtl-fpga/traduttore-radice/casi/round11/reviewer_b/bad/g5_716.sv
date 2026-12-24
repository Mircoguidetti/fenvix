//C clk=2
module g5_716(input clk, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg s0 = 1;
 reg s1;
 reg s2 = 0;
 reg [2:0] s3 = 4;
 wire s4;
 reg s5;
 wire s6;
 wire s7;
 always @(posedge s3[2] or posedge s6) if (s6) s2 <= s6; else s2 <= s2;
 assign s4 = s0;
 always @(posedge clk) begin s0 = ~s0; s0 = (s3[2] && b); end
 always @(posedge clk iff (s0 & d[2])) if ((s7 | rst_n)) s5 <= (s6 ^ ~s6); always @(posedge clk) if (s3[2]) s5 <= ~s2;
 assign s7 = s4;
 assign s6 = ~rst_n;
 always @(posedge s5) s3 <= s3 + 1;
 always @(posedge s1) s1 <= b; always @(posedge s6) if ((s6 ^ a)) s1 <= d[2];
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
