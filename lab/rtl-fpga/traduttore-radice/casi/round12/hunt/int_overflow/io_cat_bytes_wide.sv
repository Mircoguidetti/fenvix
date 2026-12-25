module io_cat_bytes_wide(input clk, input we, input [1:0] a, input [7:0] d, input [95:0] k, output logic [95:0] q, r);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[20 +: 32] <= {m[0], m[1], m[2], m[3]}; r <= {k[50:0], m[0], m[1], m[2], m[3], k[12:0]}; end
endmodule
