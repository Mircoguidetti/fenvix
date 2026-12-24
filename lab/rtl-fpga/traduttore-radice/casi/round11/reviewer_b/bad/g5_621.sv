//C clk=2
module g5_621(input clk, input rst_n, input a, input b, input [2:0] d, output [6:0] o);
 reg s0 = 0;
 wire s1;
 reg s2;
 reg [1:0] s3 = 3;
 reg s4;
 wire s5;
 assign s1 = rst_n;
 assign s5 = (b & ~s4);
 always @(posedge a) if (s4) s2 = rst_n;
 always @(posedge clk) if (!s5) s3 <= 0; else s3 <= s3; always @(posedge clk) if (b) s3 <= s3;
 always @(negedge s1) if (!s1) s0 <= 0; else if ((rst_n & ~s3[0])) s0 <= ~s0;
 always @(negedge clk or negedge rst_n) if (!rst_n) s4 = 0; else if ((rst_n & s1)) s4 = b;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
