//C clk=2
module g5_321(input clk, input rst_n, input a, input b, input [2:0] d, output [13:0] o);
 reg s0 = 1;
 wire [2:0] s1;
 reg s2;
 wire s3;
 wire [2:0] s4;
 reg [1:0] s5 = 0;
 wire s6;
 wire s7;
 reg s8;
 assign s7 = rst_n;
 assign s6 = a;
 always @(negedge b) if (s1[2]) s0 <= (s2 == b);
 always @(negedge clk) s8 = ~s5[1];
 assign s3 = a;
 assign s4 = b + s3;
 assign s1 = {3{clk | b}};
 always @(posedge clk or negedge rst_n) if (!rst_n) s2 = 0; else s2 = a; always @(posedge clk) if (s6) s2 = (~s8 == s7);
 always @(posedge clk) if (!rst_n) s5 <= 0; else s5 <= d;
 assign o = {s0, s1, s2, s3, s4, s5, s6, s7, s8};
endmodule
