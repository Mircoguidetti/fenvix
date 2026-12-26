module b1(input clk, input [15:0] a, output logic [7:0] q, output logic [15:0] r);
  always_ff @(posedge clk) begin q <= 8'(12'(a + 16'd3) >> 3); r <= 16'(8'(a) / 3); end
endmodule
