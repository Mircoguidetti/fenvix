package sp; typedef struct packed { logic v; logic [6:0] t; logic [31:0] d; } p_t; endpackage
module sw import sp::*; #(parameter B = 0) (input p_t a, b, output p_t x, y, output logic c); logic sa, sb; assign sa = a.t[B], sb = b.t[B]; always_comb begin x = '0; y = '0; c = 1'b0; if (a.v) if (sa) y = a; else x = a; if (b.v) if (sb) begin if (a.v && sa) c = 1'b1; else y = b; end else begin if (a.v && !sa) c = 1'b1; else x = b; end end endmodule
module t import sp::*; #(parameter N = 128, S = $clog2(N)) (input logic clk, rst_n, input p_t [N-1:0] i, output p_t [N-1:0] o, output logic [S-1:0][N/2-1:0] c);
  p_t [N-1:0] st [S+1], r [S+1]; assign r[0] = i;
  for (genvar s = 0; s < S; s++) begin : g for (genvar k = 0; k < N/2; k++) begin : h sw #(S-1-s) u (.a(r[s][k]), .b(r[s][k+N/2]), .x(st[s+1][2*k]), .y(st[s+1][2*k+1]), .c(c[s][k])); end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) r[s+1] <= '0; else r[s+1] <= st[s+1]; end
  assign o = r[S];
endmodule
