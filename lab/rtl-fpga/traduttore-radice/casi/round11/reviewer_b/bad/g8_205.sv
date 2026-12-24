//C clk=2,clk2=4,clk3=12@1
module g8_205(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [8:0] o);
 reg s0 = 0;
 wire s1;
 reg s2;
 reg [1:0] s3 = 3;
 reg [2:0] s4;
 reg s5;
 always @(posedge s1) if (~a) s2 <= ~s2;
 always @(posedge s3[0] or negedge s0) if (!s0) s4 <= 4; else if (s4[2]) s4 <= {s5, s4[2], ~s0};
 always @(posedge clk) if ((rst_n & s0)) s3 <= s3 + 1; else s3 <= s4;
 always @(posedge s4[1]) s5 <= ~s5;
 assign s1 = ~rst_n;
 always @(posedge clk3) s0 = ~s0;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
