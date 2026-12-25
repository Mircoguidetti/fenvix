module merge_and_cond(input clk, input c, input [7:0] a, b, output logic [7:0] q, r, output logic s, t, u);
  always_ff @(posedge clk) begin q <= c ? a : b; s <= a[0] & c; r <= c ? b : 8'd3; t <= c & (a[7:0] == b); u <= c; end
endmodule
