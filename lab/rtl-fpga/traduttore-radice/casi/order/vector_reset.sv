module vector_reset(input clk, input rst_n, input [3:0] a, input [3:0] d, output reg [3:0] q, output [3:0] v);
  assign v[2] = v[1] | a[2];
  assign v[3] = ~(v[2] & a[3]);
  assign v[1] = v[0] ^ a[1];
  assign v[0] = a[0];
  always @(posedge clk or negedge v[3]) if (!v[3]) q <= 0; else q <= d;
endmodule
