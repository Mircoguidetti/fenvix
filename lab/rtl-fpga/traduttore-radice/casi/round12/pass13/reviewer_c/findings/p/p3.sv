module p3(input clk, input [119:0] a, output logic [7:0] q);
 logic [119:0] r = 0; always_ff @(posedge clk) r <= r + a;
wire [119:0] c; assign c[0]=r[0]; genvar i; generate for(i=1;i<120;i++) begin: g wire t = c[i-1] ^ r[i]; wire u = ~t; assign c[i] = u | (r[i] & c[i-1]); end endgenerate
 always_ff @(posedge c[119]) q <= q+1; endmodule
