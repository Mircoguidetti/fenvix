module s1(input clk, input [3:0] a, output logic [7:0] q, output [3:0] o);
 logic [3:0] r = 0; always_ff @(posedge clk) r <= r + a; wire [3:0] c; assign c[0]=r[0]; genvar i;
 generate for(i=1;i<4;i++) begin: g assign c[i] = r[i] ^ c[i-1]; end endgenerate
 always_ff @(posedge c[3]) q <= q+1; assign o = c; endmodule
