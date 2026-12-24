//C clk=2
module g5_1202(input clk, input rst_n, input a, input b, input [2:0] d, output [11:0] o);
 reg s0 = 1;
 reg s1 = 0;
 reg s2 = 0;
 wire s3;
 reg [2:0] s4 = 6;
 reg s5;
 reg s6 = 0;
 reg [2:0] s7 = 6;
 always @(negedge clk or negedge s3) if (!s3) s0 = 0; else s0 = ~s0; always @(negedge clk) if (~s4[1]) s0 = s7[1];
 always @(posedge clk) if (s6) s7 = {s7[2], ~a, a};
 always @(posedge clk) if (!s1) s1 <= 0; else if (s2) s1 <= ~s1;
 always @(posedge s4[0]) begin s2 <= (s2 == s2); s2 <= (~s6 | s7[2]); end
 assign s3 = s2;
 always @(posedge s1 or negedge rst_n) if (!rst_n) s4 <= rst_n ^ a; else if (s1) s4 <= s4 + 1;
 always @(posedge clk) s6 <= s1;
 always @(posedge clk or negedge s2) if (!s2) s5 = 0; else s5 = ~s5;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
