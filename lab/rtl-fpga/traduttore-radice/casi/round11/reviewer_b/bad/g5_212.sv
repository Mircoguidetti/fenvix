//C clk=2,clk2=6@1
module g5_212(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [6:0] o);
 reg s0;
 reg s1;
 reg s2;
 reg s3;
 wire s4;
 reg s5;
 wire s6;
 always @(negedge clk) s0 <= b; always @(posedge clk) if (s2) s0 <= (s4 && s4);
 always @* if (~clk & a) s2 = ~rst_n;
 always @(a or rst_n) s3 = a;
 assign s6 = (a == ~s1);
 always @(posedge clk or negedge s3) if (!s3) s5 <= s1; else s5 <= ~s1;
 always @(a) s1 = (a & rst_n);
 assign s4 = (rst_n == d[0]);
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
