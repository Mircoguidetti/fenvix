module io_cat_wide(input clk, input we, input a, input [15:0] d, input [95:0] k, output logic [95:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[20 +: 32] <= {m[0], m[1]}; end
endmodule
