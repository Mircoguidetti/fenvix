//C clk=2,clk2=2,clk3=4
module g8_546(input clk, input clk2, input clk3, input rst_n, input a, input b, input [2:0] d, output [9:0] o);
 reg s0 = 0;
 reg [2:0] s1;
 reg s2;
 wire s3;
 reg s4 = 1;
 wire s5;
 reg [1:0] s6 = 2;
 always @(posedge clk2) if ((s6[0] & ~s4)) s0 <= a;
 always @(posedge s1[0] or negedge rst_n) if (!rst_n) s4 <= 1; else if ((a | rst_n)) s4 <= b;
 always @* if (clk) s1 = d | rst_n;
 always @(posedge s0 or negedge rst_n) if (!rst_n) s2 <= 1; else if ((~s6[0] | s4)) s2 <= (s3 & rst_n);
 always @(posedge s5) s6 <= d | s2;
 assign s3 = ~rst_n;
 assign s5 = (s4 | s4);
 assign o = {s0, s1, s2, s3, s4, s5, s6};
endmodule
