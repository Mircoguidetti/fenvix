//C clk=2,clk2=4@1
module g5_646(input clk, input clk2, input rst_n, input a, input b, input [2:0] d, output [4:0] o);
 reg s0 = 1;
 reg s1;
 reg [1:0] s2 = 3;
 reg s3;
 always @(posedge clk2) s1 = s2[1];
 always @(posedge clk iff rst_n) s2 = {s0, d[1]};
 always @* if (clk & rst_n) s3 = rst_n;
 always @(posedge clk or negedge rst_n) if (!rst_n) s0 = 1; else s0 = ~s1;
 assign o = {s0, s1, s2, s3};
endmodule
