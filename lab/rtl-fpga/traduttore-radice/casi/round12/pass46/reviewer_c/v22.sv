// bitonic sorter of 64 (key, index), pipelined every 3 stages, and top 8
module v22 #(parameter N = 16) (input logic clk, iv, input logic signed [N-1:0][15:0] k, output logic ov, output logic signed [7:0][15:0] tk, output logic [7:0][5:0] ti);
  localparam LG = $clog2(N), S = LG * (LG + 1) / 2; typedef struct packed { logic signed [15:0] k; logic [LG-1:0] i; } e_t;
  e_t [N-1:0] s [S+1]; logic [S:0] v;
  for (genvar i = 0; i < N; i++) assign s[0][i] = '{k: k[i], i: LG'(i)};
  assign v[0] = iv;
  function automatic int stage_of(int p, int q); return p * (p + 1) / 2 + q; endfunction
  for (genvar p = 0; p < LG; p++) begin : gp for (genvar q = 0; q <= p; q++) begin : gq
    localparam int T = stage_of(p, q), D = 1 << (p - q); e_t [N-1:0] n;
    for (genvar i = 0; i < N; i++) begin : gi
      if ((i & D) == 0) begin : c
        localparam bit UP = ((i >> (p + 1)) & 1) == 0; logic sw; assign sw = UP ? s[T][i].k < s[T][i+D].k : s[T][i].k > s[T][i+D].k;
        assign n[i] = sw ? s[T][i+D] : s[T][i], n[i+D] = sw ? s[T][i] : s[T][i+D];
      end
    end
    if (T % 3 == 2) begin : ff always_ff @(posedge clk) begin s[T+1] <= n; v[T+1] <= v[T]; end end else begin : cc assign s[T+1] = n; assign v[T+1] = v[T]; end
  end end
  always_comb begin ov = v[S]; for (int i = 0; i < 8; i++) begin tk[i] = s[S][i].k; ti[i] = s[S][i].i; end end
endmodule
