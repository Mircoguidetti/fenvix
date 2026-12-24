//C clk=2
module g5_111(input clk, input rst_n, input a, input b, input [2:0] d, output [15:0] o);
 reg [2:0] s0 = 7;
 reg s1 = 1;
 reg s2;
 reg [1:0] s3;
 wire s4;
 reg s5;
 reg [2:0] s6;
 reg [2:0] s7 = 0;
 wire s8;
 always @* if ((s4 == rst_n)) s5 = (~s0[2] == s2);
 always @(posedge s7[1] or posedge s5) if (s5) s0 <= 1; else if (s7[0]) s0 <= s0 + 1; else s0 <= {s7[0], ~d[2], ~b};
 assign s8 = ~s4;
 always @(s0 or rst_n) s6 = {s0[0], ~rst_n, ~s0[1]};
 always @(posedge clk iff s7[2]) if ((s6[0] && b)) s3 <= s3 + 1;
 assign s4 = (s3[0] && s0[0]);
 always @(posedge clk or negedge rst_n) if (!rst_n) s7 <= 2; else s7 <= s6;
 always @(posedge s8 or negedge s2) if (!s2) s1 = 0; else if (~d[2]) s1 = ~s1; else s1 = (s7[2] | s1);
 always @* if (~clk) s2 = (d[0] & s1);
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
