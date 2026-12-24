//C clk=2,clk2=4
module g5_357(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [6:0] o);
 reg s0;
 reg [1:0] s1 = 2;
 reg [1:0] s2 = 3;
 reg s3 = 1;
 wire s4;
 assign s4 = (rst_n && ~s2[1]);
 always @(posedge clk2) s0 = (b == a);
 always @(posedge clk2) if (!rst_n) s2 = 0; else s2 = s2 + 1; always @(posedge clk2) if (s3) s2 = d;
 always @(negedge clk2) if (!s3) s1 = 0; else s1 = {a, rst_n};
 always @(negedge clk2 or negedge s4) if (!s4) s3 <= (~b | s1[1]); else if (rst_n) s3 <= s0;
 assign o = {s0, s1, s2, s3, s4};
endmodule
