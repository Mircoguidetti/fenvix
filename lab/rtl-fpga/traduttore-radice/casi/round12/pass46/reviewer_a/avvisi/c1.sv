module c1 #(parameter int unsigned N = 9)(input clk, input [5:0] n, input d, output logic [7:0] m);
 typedef logic [((N > 32'd1) ? $clog2(N) : 1) - 1:0] idx_t;
 always_ff @(posedge clk) m[idx_t'(n)] <= d;
endmodule
