module t(input logic clk, input logic [7:0] x, output logic [7:0] y); always_ff @(posedge clk) begin logic [7:0] n = 8'd3; n = n + x; y <= n; end endmodule
