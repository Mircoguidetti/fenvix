module dvc(input clk, output reg o = 1); always @(posedge clk) o <= ~o; endmodule
module dv3(input clk, input rst_n, input [7:0] d, output reg [7:0] q, output reg [7:0] n); wire ck; dvc u(clk, ck); initial n = 0; always @(posedge ck) begin q <= d; n <= n + 1; end endmodule
