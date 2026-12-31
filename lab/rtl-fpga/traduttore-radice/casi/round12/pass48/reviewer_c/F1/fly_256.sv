// a network of 2x2 switches (butterfly, omega, Benes) in one block: the output of each switch is chosen by a bit
module t #(parameter N = 256, W = 16, S = $clog2(N)) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [S-1:0][N/2-1:0] c, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] st [S+1];
  always_comb begin
    st[0] = d;
    for (int s = 0; s < S; s++) begin
      st[s+1] = '0;
      for (int k = 0; k < N/2; k++) begin
        st[s+1][2*k + 32'(c[s][k])] = st[s][k];
        st[s+1][2*k + 32'(!c[s][k])] = st[s][k + N/2];
      end
    end
  end
  always_ff @(posedge clk) q <= st[S];
endmodule
