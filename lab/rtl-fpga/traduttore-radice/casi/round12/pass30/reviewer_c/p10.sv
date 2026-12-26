module sub(input clk, input [6:0] a, b, input m, output reg y, output reg [15:0] z);
 always @(posedge clk) begin : blk reg [6:0] t; integer k; if (m) t = a; else for (k = 0; k < 7; k = k + 1) t[k] = a[6-k]; y <= t == b; z <= t + 16'd1; end
endmodule
module p10(input clk, input [6:0] a, b, input m, output y, output [15:0] z); sub u(.*); endmodule
