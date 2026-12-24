//C clk=2
module g5_1089(input clk, input rst_n, input a, input b, input [2:0] d, output [10:0] o);
 reg s0 = 1;
 reg s1;
 reg s2;
 reg s3 = 0;
 reg s4 = 1;
 reg s5;
 reg [2:0] s6;
 reg s7;
 wire s8;
 always @(negedge s1 or negedge s7) if (!s7) s3 = 0; else if (rst_n) s3 = (~s1 | s6[0]);
 always @(posedge clk) if (s6[0]) s4 = ~s4;
 always @(posedge s7) s2 = ~s2;
 always @(d) s1 = ~s0;
 always @(negedge clk) s6 <= s6 + 1; always @(negedge clk) if (s1) s6 <= b ^ rst_n;
 always @(b) s7 = ~b;
 assign s8 = (rst_n && s4);
 always @* if (clk & ~b) s5 = (rst_n && d[2]);
 always @(negedge clk or negedge rst_n) if (!rst_n) s0 <= 1; else if ((s1 == s4)) s0 <= s6[0];
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
