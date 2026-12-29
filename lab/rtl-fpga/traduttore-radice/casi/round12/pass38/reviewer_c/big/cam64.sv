module cam64 #(parameter N=64, W=48)(input logic clk, rst_n, we, inv, input logic [5:0] wa, input logic [W-1:0] wt, k, output logic hit, output logic [5:0] idx, output logic multi);
  logic [N-1:0][W-1:0] t; logic [N-1:0] v, m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= '0; else begin if (we) v[wa] <= 1; if (inv) v <= v & ~m; end
  always_ff @(posedge clk) if (we) t[wa] <= wt; always_comb for (int i=0;i<N;i++) m[i] = v[i] && t[i]==k; always_comb begin idx = 0; for (int i=N-1;i>=0;i--) if (m[i]) idx = i; end assign hit = |m; assign multi = |(m & (m - 1));
endmodule
