//C clk=2
module g5_512(input clk, input rst_n, input a, input b, input [2:0] d, output [10:0] o);
 reg s0 = 1;
 reg [2:0] s1;
 reg s2;
 reg [1:0] s3;
 reg [2:0] s4 = 0;
 reg s5 = 1;
 always @(posedge s1[1]) begin s3 = s1; s3 = s3; end
 always @(b or s0) s1 = s0 | s0;
 always @(posedge clk) s4 <= s4 + 1;
 always @(posedge s1[0] or negedge rst_n) if (!rst_n) s0 <= 0; else if ((s3[0] & d[0])) s0 <= s0;
 always @(posedge s4[2] iff (a | s3[0])) s2 = ~s2;
 always @(posedge s3[1] or negedge s5) if (!s5) s5 <= 1; else if ((~rst_n & b)) s5 <= (rst_n == s2); else s5 <= s1[2];
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
