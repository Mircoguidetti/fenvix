//C f01 clk=2
// all in one big always_comb: wavefront allocator with structs, credits, and mux of wide data by loops with break
package f1; localparam int N = 16; typedef struct packed { logic v; logic [$clog2(N)-1:0] dst; logic [1:0] pr; } rq_t; typedef struct packed { logic [127:0] d; logic l; } fl_t; endpackage
module f01 import f1::*; (input clk, rst_n, input rq_t [N-1:0][3:0] rq, input fl_t [N-1:0][3:0] f, output logic [N-1:0][3:0] g, output fl_t [N-1:0] o, output logic [N-1:0] ov, input [N-1:0] cr);
  logic [N-1:0][2:0] c; logic [N-1:0][$clog2(N)-1:0] pt; logic [N-1:0] ibusy, obusy; logic [N-1:0][$clog2(N)-1:0] sel; logic [N-1:0][1:0] sv;
  always_comb begin
    g = '0; ibusy = '0; obusy = '0; sel = '0; sv = '0;
    for (int p = 3; p >= 0; p--)
      for (int d = 0; d < N; d++) begin
        for (int k = 0; k < N; k++) begin
          automatic logic [$clog2(N)-1:0] i = $clog2(N)'(k) + pt[d];
          for (int v = 0; v < 4; v++) if (!ibusy[i] && !obusy[d] && rq[i][v].v && rq[i][v].dst == d && rq[i][v].pr == p && c[d] != 0) begin g[i][v] = 1; ibusy[i] = 1; obusy[d] = 1; sel[d] = $clog2(N)'(i); sv[d] = 2'(v); break; end
          if (obusy[d]) break;
        end
      end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= '0; pt <= '0; for (int i = 0; i < N; i++) c[i] <= 3'd4; end else begin ov <= obusy; for (int d = 0; d < N; d++) begin c[d] <= c[d] + 3'(cr[d]) - 3'(obusy[d]); if (obusy[d]) begin o[d] <= f[sel[d]][sv[d]]; pt[d] <= sel[d] + 1; end end end
endmodule
