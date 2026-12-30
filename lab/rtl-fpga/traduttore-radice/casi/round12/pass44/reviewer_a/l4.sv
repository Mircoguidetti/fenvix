module l4(input clk, input [7:0] d, output logic [1:0][7:0] y);
 logic [7:0] m [2]; logic [7:0] r, q; always_ff @(posedge clk) begin r <= d; q <= q + r; end assign m[0]=r; assign m[1]=8'h11;
 for (genvar i=0;i<2;i++) begin:g always @(m[i]) y[i] = m[i] ^ q; end
endmodule
