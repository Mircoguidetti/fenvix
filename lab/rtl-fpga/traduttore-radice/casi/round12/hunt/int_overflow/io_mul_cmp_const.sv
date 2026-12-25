module io_mul_cmp_const(input clk, input we, input a, input [15:0] d, output logic q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[0] * m[1] > 32'h8000_0000; end
endmodule
