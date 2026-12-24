//C clk=2,clk2=10@3,clk3=10@4
module g8_505(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [4:0] o);
 reg s0 = 1;
 wire s1;
 reg s2;
 reg s3 = 1;
 reg s4;
 assign s1 = s0;
 always @* if (~clk) s4 = d[0];
 always @(negedge clk) if (~d[1]) s0 <= (b | ~s3);
 always @(posedge s1) s3 = ~s3;
 always @(posedge clk or negedge rst_n) if (!rst_n) s2 <= 1; else if (s4) s2 <= ~s2; else s2 <= a;
 assign o = {s0, s1, s2, s3, s4};
endmodule
