// barrel / compress network: pack valid bytes to the left; prefix popcount
module h3 #(parameter int N = 128)(input logic clk, input logic [N-1:0] v, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [$clog2(N+1)-1:0] n);
  logic [N-1:0][7:0] t; logic [$clog2(N+1)-1:0] c;
  always_comb begin t = '0; c = '0; for (int i=0;i<N;i++) if (v[i]) begin t[c[$clog2(N)-1:0]] = d[i]; c = c + 1'b1; end end
  always_ff @(posedge clk) begin q <= t; n <= c; end
endmodule
