// pixel/tensor address generator nested counters with structs in loops, negative strides, modulo wrap
module t #(parameter D=3)(input logic clk, rst, st, step, input logic [D-1:0][3:0] lim, input logic signed [D-1:0][7:0] str, input logic [11:0] base, output logic [11:0] ad, output logic done, output logic [D-1:0] wrap);
 typedef struct {logic [3:0] c;} u_t; logic [3:0] c[D]; logic signed [11:0] off[D]; logic act; logic cy;
 always_comb begin cy = step & act; for (int i=0;i<D;i++) begin wrap[i] = cy && c[i]==lim[i]; cy = wrap[i]; end ad = base; foreach (off[i]) ad += off[i]; end
 always_ff @(posedge clk) if (rst) begin act<=0; done<=0; end else begin done<=0; if (st) begin act<=1; foreach (c[i]) begin c[i]<='0; off[i]<='0; end end else begin automatic logic k = step&act; for (int i=0;i<D;i++) if (k) begin if (wrap[i]) begin c[i]<=0; off[i]<=0; end else begin c[i]<=c[i]+1; off[i]<=off[i]+str[i]; k=0; end end if (wrap[D-1]) begin act<=0; done<=1; end end end endmodule
