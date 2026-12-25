module merge_array_block(input clk, input c, input [1:0] i, input [7:0] a, b, output logic [7:0] q, r);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin
    m[0] = c ? a : m[1]; m[i] = c ? b : m[0]; q <= c ? m[0] : m[i]; m[1] = c ? m[i] : a; r <= c ? m[1] : m[0]; end
endmodule
