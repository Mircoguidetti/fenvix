module t(input clk, output logic [7:0] y); wire [7:0] w[2] = '{8'd3, 8'd4}; logic [7:0] r = w[1]; always_ff @(posedge clk) begin r <= r + 1; y <= r; end endmodule
