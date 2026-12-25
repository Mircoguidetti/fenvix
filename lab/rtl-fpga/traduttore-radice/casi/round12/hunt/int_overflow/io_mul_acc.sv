module io_mul_acc(input clk, input we, input a, input [15:0] d, output logic [39:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= q + 40'(32'(m[0]) * 32'(m[1])); end
endmodule
