module l6(input clk, input [7:0] d, output logic [1:0][7:0] y);
 logic [7:0] m [2]; logic [7:0] r, q; always_ff @(posedge clk) begin r <= d; q <= q + r; end assign m[0]=r; assign m[1]=8'h11;
 always @(m[0]) y[0] = m[0] ^ q; always @(m[1]) y[1] = m[1] ^ q;
endmodule
