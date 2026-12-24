module whole_cond(input clk, input s, input t, input [1:0] a, input [7:0] d, output [7:0] y, output [7:0] z);
  logic [7:0] m [4], n [4], k [4], c [4]; localparam logic [7:0] T [4] = '{1, 2, 3, 4};
  always_ff @(posedge clk) begin m[a] <= d; n[~a] <= d + 1; k <= s ? m : n; end
  always_comb c = t ? k : (s ? T : '{d, 8'd7, d ^ 8'd3, 8'd0});
  assign y = k[a], z = c[a];
endmodule
