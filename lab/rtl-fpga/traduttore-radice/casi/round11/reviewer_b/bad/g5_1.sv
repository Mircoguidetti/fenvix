//C clk=2
module g5_1(input clk, input rst_n, input a, input b, input [2:0] d, output [10:0] o);
 reg s0 = 0;
 reg [1:0] s1;
 reg [2:0] s2;
 reg [1:0] s3 = 0;
 wire s4;
 wire [1:0] s5;
 assign s4 = (~rst_n && s1[0]);
 always @(posedge clk) if (a) s1 = s3 + s0; always @(posedge clk) if (d[0]) s1 = {a, ~s1[0]};
 always @(negedge clk or negedge rst_n) if (!rst_n) s0 = 0; else if (s4) s0 = ~s0;
 always @(posedge clk) begin s3 <= s3 + 1; s3 <= s3; end
 always @* if (s0) s2 = {~d[0], b, s1[0]};
 assign s5 = a ^ b;
 assign o = {s0, s1, s2, s3, s4, s5};
endmodule
