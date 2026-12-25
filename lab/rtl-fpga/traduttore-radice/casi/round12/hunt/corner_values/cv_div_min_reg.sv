module cv_div_min_reg(input clk, input [1:0] m, output logic signed [31:0] q, output logic signed [63:0] w);
  logic signed [31:0] x, y; logic signed [63:0] c, d;
  always_ff @(posedge clk) begin x <= m[0] ? 32'sh8000_0000 : 32'sd100; y <= m[1] ? -1 : 7; c <= m[0] ? 64'sh8000_0000_0000_0000 : -64'sd9; d <= m[1] ? -64'sd1 : 64'sd2; q <= x / y; w <= c / d; end
endmodule
