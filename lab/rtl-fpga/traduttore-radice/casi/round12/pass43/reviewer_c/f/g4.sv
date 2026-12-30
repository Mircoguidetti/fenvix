module tlb #(parameter int N = 128, V = 36, P = 28) (input logic clk, rst_n, lk, fill, inv, input logic [V-1:0] va, input logic [15:0] asid, input logic [P-1:0] fpa, input logic [2:0] fsz, output logic hit, multi, output logic [P-1:0] pa);
 typedef struct packed { logic v, g; logic [2:0] sz; logic [15:0] asid; logic [V-1:0] va; logic [P-1:0] pa; } e_t; e_t t [N]; logic [N-1:0] h; logic [N-2:0] plru; logic [$clog2(N)-1:0] hi, vic;
 always_comb for (int i = 0; i < N; i++) h[i] = t[i].v && (t[i].g || t[i].asid == asid) && ((t[i].va ^ va) >> (3*t[i].sz)) == 0;
 always_comb begin hi = '0; for (int i = 0; i < N; i++) if (h[i]) hi |= $clog2(N)'(i); end
 assign hit = |h & lk; assign multi = (h & (h - 1)) != 0; assign pa = t[hi].pa;
 always_comb begin automatic int n = 0; vic = '0; for (int l = 0; l < $clog2(N); l++) begin vic[$clog2(N)-1-l] = plru[n]; n = 2*n + 1 + int'(plru[n]); end end
 task automatic touch(input logic [$clog2(N)-1:0] w); int n; n = 0; for (int l = $clog2(N)-1; l >= 0; l--) begin plru[n] <= ~w[l]; n = 2*n + 1 + int'(w[l]); end endtask
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < N; i++) t[i].v <= 1'b0; plru <= '0; end else begin
  if (hit) touch(hi); if (inv) for (int i = 0; i < N; i++) if (t[i].asid == asid && !t[i].g) t[i].v <= 1'b0;
  if (fill) begin t[vic] <= '{v: 1'b1, g: &asid, sz: fsz, asid: asid, va: va, pa: fpa}; touch(vic); end end
endmodule
