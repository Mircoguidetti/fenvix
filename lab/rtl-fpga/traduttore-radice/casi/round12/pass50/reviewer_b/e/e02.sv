// tensor address generator: nested counters with strides, signed, early end
module e02 #(parameter D=4, W=10)(input logic clk, rst_n, start, step, input logic [D-1:0][W-1:0] lim, input logic signed [D-1:0][W-1:0] str, input logic [15:0] base, output logic [15:0] addr, output logic busy, last, output logic [D-1:0] wrap);
  logic [D-1:0][W-1:0] cnt; logic signed [D-1:0][19:0] off; logic [D:0] car;
  always_comb begin car[0] = step & busy; for (int d = 0; d < D; d++) begin wrap[d] = cnt[d] == lim[d]; car[d+1] = car[d] & wrap[d]; end last = &wrap; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy <= 1'b0; cnt <= '0; off <= '0; end
    else if (start && !busy) begin busy <= 1'b1; cnt <= '0; off <= '0; end
    else begin for (int d = 0; d < D; d++) if (car[d]) begin cnt[d] <= wrap[d] ? '0 : cnt[d] + 1'b1; off[d] <= wrap[d] ? '0 : $signed(off[d]) + 20'($signed(str[d])); end if (car[D]) busy <= 1'b0; end
  always_comb begin automatic logic signed [19:0] s = $signed({4'b0, base}); foreach (off[d]) s += $signed(off[d]); addr = s[15:0]; end
endmodule
