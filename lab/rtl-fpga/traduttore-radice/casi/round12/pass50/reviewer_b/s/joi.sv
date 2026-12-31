// intersection of two sorted lists with two pointers, all in one cycle
module joi #(parameter N=SIZE, W=8, L=$clog2(N)+1)(input logic clk, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0][7:0] x, y, output logic [17:0] s, output logic [L-1:0] n);
  always_ff @(posedge clk) begin automatic int i = 0, j = 0; automatic logic [17:0] t = 0; automatic logic [L-1:0] c = 0; for (int k = 0; k < 2*N; k++) if (i < N && j < N) begin if (a[i] == b[j]) begin t += x[i] * y[j]; c++; i++; j++; end else if (a[i] < b[j]) i++; else j++; end s <= t; n <= c; end
endmodule
