// ring with bypass, reorder buffer by tag, credits per destination
module t #(parameter N = 16, W = 256, T = 32) (input logic clk, rst_n, input logic [N-1:0] iv, input logic [N-1:0][$clog2(N)-1:0] idst, input logic [N-1:0][$clog2(T)-1:0] itag, input logic [N-1:0][W-1:0] id, output logic [N-1:0] ir, input logic [N-1:0] pop, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] od);
  typedef struct packed { logic v; logic [$clog2(N)-1:0] dst; logic [$clog2(T)-1:0] tag; logic [W-1:0] d; } s_t; s_t [N-1:0] r; 
  for (genvar i = 0; i < N; i++) begin : g s_t up; assign up = r[(i + N - 1) % N]; logic hit; assign hit = up.v && up.dst == i; assign ir[i] = !up.v || hit;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) r[i] <= '0; else r[i] <= (up.v && !hit) ? up : '{v: iv[i], dst: idst[i], tag: itag[i], d: id[i]};
    logic [W-1:0] rob [T]; logic [T-1:0] val; logic [$clog2(T)-1:0] hd; always_ff @(posedge clk) if (hit) rob[up.tag] <= up.d;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin val <= '0; hd <= '0; end else begin if (hit) val[up.tag] <= 1'b1; if (ov[i] && pop[i]) begin val[hd] <= 1'b0; hd <= hd + 1'b1; end end assign ov[i] = val[hd], od[i] = rob[hd]; end
endmodule
