

module p3(input clk, input signed [7:0] a, input signed [3:0] b, output logic [3:0] r); logic signed [7:0] m; always_ff @(posedge clk) begin m = a ** b; r <= m; end endmodule














