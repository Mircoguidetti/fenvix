// byte shuffle of 256 lanes (any to any), slides, and a benes-like butterfly made of loops
module t08 #(parameter N = 512) (input logic clk, input logic [1:0] op, input logic [N-1:0][7:0] a, b, idx, input logic [$clog2(N)-1:0] sl, input logic [N-1:0] m, output logic [N-1:0][7:0] y);
  logic [N-1:0][7:0] sh, up, bf; logic [N-1:0][7:0] st [$clog2(N)+1];
  always_comb begin
    for (int i = 0; i < N; i++) begin sh[i] = idx[i] < N ? a[idx[i][$clog2(N)-1:0]] : 8'h0; up[i] = i >= sl ? a[i - sl] : b[i]; end
    st[0] = a;
    for (int s = 0; s < $clog2(N); s++) for (int i = 0; i < N; i++) st[s+1][i] = sl[s] ? st[s][i ^ (1 << s)] : st[s][i];
    bf = st[$clog2(N)];
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) if (m[i]) case (op) 0: y[i] <= sh[i]; 1: y[i] <= up[i]; 2: y[i] <= bf[i]; default: y[i] <= a[i] ^ b[i]; endcase
endmodule
