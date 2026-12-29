package p; typedef struct packed { logic v; logic [3:0] id; logic signed [7:0] x; } e_t; endpackage
module u import p::*; #(parameter int N=2)(input e_t [N-1:0] i, output e_t o); always_comb begin o = '0; for (int k=0;k<N;k++) if (i[k].v && (!o.v || i[k].x > o.x)) o = i[k]; end endmodule
module t import p::*; (input logic clk, input e_t in [2][3], output e_t o [2]); e_t [1:0][2:0] r; for (genvar g=0;g<2;g++) begin for (genvar h=0;h<3;h++) always_ff @(posedge clk) r[g][h] <= in[g][2-h]; u #(3) w(.i(r[g]), .o(o[g])); end endmodule
