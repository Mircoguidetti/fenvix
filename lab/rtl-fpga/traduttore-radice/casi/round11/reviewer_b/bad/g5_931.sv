//C clk=2
module g5_931(input clk, input rst_n, input a, input b, input [2:0] d, output [8:0] o);
 reg s0 = 0;
 wire [2:0] s1;
 reg [1:0] s2 = 2;
 reg s3;
 reg [1:0] s4;
 always @(posedge clk) s0 = ~s0;
 always @* if (clk) s4 = {~s0, s1[0]};
 assign s1 = d;
 always @(posedge clk) s3 = ~s3;
 always @(negedge clk) if (!rst_n) s2 = 0; else if (~rst_n) s2 = s4 - a; always @(posedge clk) if ((s0 ^ b)) s2 = rst_n - s2;
 assign o = {s0, s1, s2, s3, s4};
endmodule
