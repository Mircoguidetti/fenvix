module u05 #(parameter N = 64) (input logic clk, input logic [N-1:0] v, input logic [N-1:0][5:0] t, output logic [N-1:0][5:0] src, output logic [N-1:0] cf, uv); // conflict finder: who is the first one with the same target, unique list
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin cf[i] <= 0; src[i] <= 6'(i); uv[i] <= v[i]; for (int j = 0; j < i; j++) if (v[j] && v[i] && t[i] == t[j]) begin cf[i] <= 1; src[i] <= 6'(j); uv[i] <= 0; break; end end
endmodule
