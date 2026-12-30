module t(input clk, input [1:0] a, b, input [3:0] c, input [3:0] v, output logic [3:0] y, output logic [1:0] f, output logic z);
// not all written: a latch or an old value that has to be seen
logic g [4], h [4];
always_comb begin
  for (int i = 0; i < 4; i++) g[i] = v[i];
  for (int i = 0; i < 4; i++) if (c[i]) g[a + 2'(i)] = g[b - 2'(i)] ^ v[i];
  for (int i = 0; i < 4; i++) begin y[i] = g[2'(i) ^ b]; end
  f = 0; for (int i = 0; i < 4; i++) if (g[a ^ 2'(i)]) begin f = 2'(i); break; end
end
always_latch begin
  for (int i = 0; i < 4; i++) if (c[i]) h[a + 2'(i)] = v[i];
  if (c == 5) for (int i = 0; i < 4; i++) h[b + 2'(i)] = ~h[a - 2'(i)];
end
assign z = h[b];
endmodule
