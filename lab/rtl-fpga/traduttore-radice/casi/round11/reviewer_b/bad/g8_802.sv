//C clk=6@2,clk2=2,clk3=2
module g8_802(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [6:0] o);
 reg s0 = 1;
 reg [2:0] s1;
 reg s2 = 0;
 reg [1:0] s3 = 1;
 always @(s0) s1 = {s0, s0, s0};
 always @(posedge clk or negedge rst_n) if (!rst_n) s2 <= 0; else s2 <= (a & s1[0]);
 always @(posedge clk) if (!rst_n) s0 <= 0; else s0 <= (s2 & b);
 always @(posedge s1[0]) if (~s2) s3 <= s3 + 1;
 assign o = {s0, s1, s2, s3};
endmodule
