//# j
module t(input clk, input [7:0] a, output reg [7:0] o, output reg [7:0] p); always @(negedge clk) o = a; always @(posedge clk) p = o; reg t0 = 0; always @(posedge clk) t0 <= ~t0; reg [3:0] k = 0; always @(posedge t0) k <= k + 1; always @(negedge t0) o[7:4] = k; endmodule
