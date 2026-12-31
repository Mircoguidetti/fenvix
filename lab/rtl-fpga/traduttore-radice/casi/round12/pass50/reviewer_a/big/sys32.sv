package a; typedef struct packed {logic v, l; logic signed [7:0] d;} op_t; typedef struct packed {logic v; logic signed [23:0] d;} ac_t; endpackage
module pe import a::*; (input clk, rst_n, input [1:0] mode, input op_t wi, ai, input ac_t pi, output op_t wo, ao, output ac_t po);
 logic signed [7:0] w [2]; logic s; logic signed [15:0] m; logic en; always_latch if (!clk) en = ai.v | pi.v | wi.v | ~rst_n; wire g = clk & en;
 assign m = ai.d * w[s];
 always_ff @(posedge g or negedge rst_n) if (!rst_n) begin s<=0; wo<='0; ao<='0; po<='0; end else begin wo<=wi; ao<=ai; if (wi.v) w[~s]<=wi.d; if (wi.l) s<=~s; po.v<=ai.v|pi.v; if (mode==1) po.d <= pi.d+24'(m); else po.d <= (ai.l?24'sd0:po.d)+24'(m); end
endmodule
module t import a::*; #(parameter N=32)(input clk, rst_n, input [1:0] mode, input op_t [N-1:0] w, x, output ac_t [N-1:0] y);
 op_t wv [N+1][N], xh [N][N+1]; ac_t p [N+1][N];
 for (genvar i=0;i<N;i++) begin : r assign wv[0][i]=w[i], xh[i][0]=x[i], p[0][i]='0, y[i]=p[N][i]; for (genvar j=0;j<N;j++) begin : c pe u(.clk,.rst_n,.mode,.wi(wv[i][j]),.ai(xh[i][j]),.pi(p[i][j]),.wo(wv[i+1][j]),.ao(xh[i][j+1]),.po(p[i+1][j])); end end
endmodule
