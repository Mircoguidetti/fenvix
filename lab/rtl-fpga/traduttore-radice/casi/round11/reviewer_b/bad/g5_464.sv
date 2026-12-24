//C clk=2
module g5_464(input clk, input rst_n, input a, input b, input [2:0] d, output [7:0] o);
 reg s0;
 reg [2:0] s1;
 reg s2;
 reg s3;
 reg s4 = 1;
 wire s5;
 always @(posedge s5) s1 = s1 + 1;
 assign s5 = s4;
 always @(posedge clk or negedge rst_n) if (!rst_n) s0 <= 0; else s0 <= s2;
 always @(posedge clk or negedge rst_n) if (!rst_n) s4 = (b | s4); else if ((~s5 | s1[2])) s4 = (b ^ d[0]);
 always @(posedge clk) s2 <= ~s2;
 always @(posedge clk or negedge rst_n) if (!rst_n) s3 <= 1; else s3 <= ~s3;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
