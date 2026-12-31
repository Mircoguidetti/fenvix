//T t
// sparse compactor + prefix popcount
module t(input clk, input [8-1:0] m, input [8-1:0][7:0] d, output logic [8-1:0][7:0] q, output logic [$clog2(8):0] n);
 localparam N = 8; logic [$clog2(N):0] c; logic [N-1:0][7:0] o;
 always_comb begin c = 0; o = '0; for (int i = 0; i < N; i++) if (m[i]) begin o[c[$clog2(N)-1:0]] = d[i]; c++; end end
 always_ff @(posedge clk) begin q <= o; n <= c; end
endmodule
