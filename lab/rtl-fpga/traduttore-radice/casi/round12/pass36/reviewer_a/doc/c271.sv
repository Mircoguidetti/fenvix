module t(input logic clk, input logic [3:0] n, input logic [7:0] b, output logic [7:0] q); logic [-1:6][7:0] m; always_ff @(posedge clk) begin m[n-1] <= b; q <= m[-1]; end endmodule
