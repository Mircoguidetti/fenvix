module merge_and_mask(input clk, input [2:0] k, input [7:0] a, b, output logic [7:0] q, r, x, output logic s, t, u);
  wire c = k == 3'd2;
  always_ff @(posedge clk) begin q <= c ? a + 1 : b; s <= (a > b) & c; r <= {7'b0, c} & a; t <= c & ~a[3]; u <= ~c; x <= c ? 8'h1 : x; if (c) x[3] <= b[0]; end
endmodule
