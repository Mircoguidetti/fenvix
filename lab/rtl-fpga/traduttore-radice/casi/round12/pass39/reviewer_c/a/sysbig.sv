// 16x16 with PE instances, zero-gating clocks, double-buffered weights; 256 icg
module pe(input clk,rst_n, input logic signed [7:0] a, output logic signed [7:0] ao, input logic signed [23:0] p, output logic signed [23:0] po, input logic v, output logic vo, input logic wl, sel, input logic signed [7:0] wi, output logic signed [7:0] wo);
 logic signed [7:0] w [2]; logic en, gck; always_latch if (!clk) en=v; assign gck=clk&en; assign wo=w[~sel];
 always_ff @(posedge clk) if (wl) w[~sel]<=wi; always_ff @(posedge clk or negedge rst_n) if (!rst_n) vo<=0; else vo<=v;
 always_ff @(posedge gck or negedge rst_n) if (!rst_n) begin ao<='0; po<='0; end else begin ao<=a; po<=p+24'(a*w[sel]); end
endmodule
module sysbig #(parameter N=16)(input clk,rst_n, input logic signed [N-1:0][7:0] a, input logic [N-1:0] v, input logic wl, sel, input logic signed [N-1:0][7:0] wi, output logic signed [N-1:0][23:0] y, output logic [N-1:0] vo);
 logic signed [7:0] h [N][N+1], w [N+1][N]; logic signed [23:0] p [N+1][N]; logic vv [N][N+1];
 for (genvar r=0;r<N;r++) begin assign h[r][0]=a[r], vv[r][0]=v[r], w[0][r]=wi[r], p[0][r]='0, y[r]=p[N][r], vo[r]=vv[r][N];
 for (genvar c=0;c<N;c++) pe u(.clk,.rst_n,.a(h[r][c]),.ao(h[r][c+1]),.p(p[r][c]),.po(p[r+1][c]),.v(vv[r][c]),.vo(vv[r][c+1]),.wl,.sel,.wi(w[r][c]),.wo(w[r+1][c])); end
endmodule
