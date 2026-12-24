//C clk=2
module g5_943(input clk, input rst_n, input a, input b, input [2:0] d, output [10:0] o);
 reg s0;
 reg [2:0] s1;
 reg s2;
 reg s3;
 wire s4;
 reg s5 = 1;
 reg [1:0] s6 = 0;
 wire s7;
 always @(posedge clk or negedge s3) if (!s3) s6 <= 3; else s6 <= d;
 always @(posedge clk or posedge s0) if (s0) s0 = 1; else if ((b | ~s5)) s0 = (s0 == s4);
 assign s4 = ~b;
 always @(posedge clk) if ((~s3 && rst_n)) s3 = d[2]; always @(posedge clk) if ((s1[0] | s2)) s3 = (s1[1] == s7);
 assign s7 = s2;
 always @(posedge s0) begin s5 <= ~s5; s5 <= (b & s3); end
 always @(negedge clk) if ((s5 | b)) s1 = s1 + 1;
 always @(posedge clk) if (s2) s2 <= s5;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7};
endmodule
