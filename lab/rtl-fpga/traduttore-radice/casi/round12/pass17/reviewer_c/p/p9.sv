module t(input clk, input [7:0] d, input scl, inout sda, output logic [7:0] q); logic o; assign sda = o ? 1'b0 : 1'bz; always_ff @(posedge clk) begin o <= d[0]; q <= {q, sda}; end endmodule
