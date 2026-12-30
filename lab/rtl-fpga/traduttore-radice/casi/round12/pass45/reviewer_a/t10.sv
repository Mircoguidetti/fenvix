module t10 #(parameter N = 64)(input clk, input [N-1:0] m, input [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [N-1:0] v);
 logic [N-1:0][7:0] o [1]; logic [$clog2(N):0] p;
 always_comb begin o[0] = '0; p = 0; for (int i = 0; i < N; i++) if (m[i]) begin o[0][p[$clog2(N)-1:0]] = d[i]; p++; end end
 always_ff @(posedge clk) begin q <= o[0]; for (int i = 0; i < N; i++) v[i] <= i < p; end
endmodule
