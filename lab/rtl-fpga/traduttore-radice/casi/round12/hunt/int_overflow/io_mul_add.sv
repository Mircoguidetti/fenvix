module io_mul_add(input clk, input we, input a, input [15:0] d, output logic [31:0] q, output z);
  logic [15:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[{a, d[0]}] <= d; end
  assign q = 32'(m[0]) * 32'(m[1]) + 32'(m[2]) * 32'(m[3]); assign z = q < 32'(m[2]);
endmodule
