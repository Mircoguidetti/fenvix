//C clk=2
module g5_772(input clk, input rst_n, input a, input b, input [2:0] d, output [7:0] o);
 reg [2:0] s0 = 7;
 reg s1;
 wire [2:0] s2;
 reg s3;
 always @(negedge clk) s0 <= s0 + 1; always @(negedge clk) if (d[0]) s0 <= {~d[0], rst_n, rst_n};
 always @(posedge clk or negedge rst_n) if (!rst_n) s3 = 1; else s3 = (d[0] && s2[2]);
 always @* if (~clk & rst_n) s1 = d[0];
 assign s2 = s1 | rst_n;
 assign o = {s0, s1, s2, s3};
endmodule
