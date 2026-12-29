module t(input clk, input [31:0] a, b, output logic [31:0] y); logic s; logic [7:0] e; logic [24:0] m; logic [7:0] d; logic [23:0] mb;
 always_comb begin automatic logic [31:0] x = a, z = b; if (a[30:0] < b[30:0]) {x, z} = {b, a}; d = x[30:23] - z[30:23]; mb = {1'b1, z[22:0]} >> d; s = x[31]; m = x[31] ^ z[31] ? {1'b1, x[22:0]} - mb : {1'b1, x[22:0]} + mb; e = x[30:23];
  if (m[24]) begin m >>= 1; e += 1; end else for (int i=0;i<24;i++) if (!m[23]) begin m <<= 1; e--; end end
 always_ff @(posedge clk) y <= {s, e, m[22:0]}; endmodule
