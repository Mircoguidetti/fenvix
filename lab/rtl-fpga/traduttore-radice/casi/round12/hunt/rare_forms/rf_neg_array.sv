module rf_neg_array(input clk, input [7:0] a, input signed [1:0] i, output logic [7:0] q, r);
  logic [7:0] m [-2:1]; always_ff @(posedge clk) begin m[i] <= a; q <= m[-2]; r <= m[i]; end
endmodule
