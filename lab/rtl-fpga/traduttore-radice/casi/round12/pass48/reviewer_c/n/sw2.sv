package sp; typedef struct packed { logic v; logic [6:0] t; logic [31:0] d; } p_t; endpackage
module t import sp::*; #(parameter N = 128, S = $clog2(N)) (input logic clk, rst_n, input p_t [N-1:0] i, output p_t [N-1:0] o);
  p_t [N-1:0] r [S+1]; assign r[0] = i;
  for (genvar s = 0; s < S; s++) begin : g for (genvar k = 0; k < N/2; k++) begin : h
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r[s+1][2*k] <= '0; r[s+1][2*k+1] <= '0; end else begin r[s+1][2*k].v <= 0; r[s+1][2*k+1].v <= 0; if (r[s][k].v) r[s+1][{6'(k), r[s][k].t[S-1-s]}] <= r[s][k]; if (r[s][k+N/2].v) r[s+1][{6'(k), r[s][k+N/2].t[S-1-s]}] <= r[s][k+N/2]; end end end
  assign o = r[S];
endmodule
