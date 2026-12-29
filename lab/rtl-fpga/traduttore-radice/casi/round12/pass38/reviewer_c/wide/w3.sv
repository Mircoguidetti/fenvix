module w3 #(parameter N=96)(input logic clk, input logic [N-1:0] v, input logic [N-1:0][3:0] x, input logic [6:0] b, output logic [7:0] q, output logic [7:0] tot);
  logic [7:0] c [N+1]; always_comb begin c[0] = 0; for (int i=0;i<N;i++) c[i+1] = c[i] + (v[i] ? 8'(x[i]) : 8'd0); end always_ff @(posedge clk) begin q <= c[b]; tot <= c[N]; end
endmodule
