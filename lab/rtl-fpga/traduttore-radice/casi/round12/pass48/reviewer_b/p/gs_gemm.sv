// weight-stationary array in one always_ff with 2d unpacked arrays, <=, valid ripple, output accum and clear
module t(input clk, rst_n, ld, input signed [7:0] wi[3], input signed [7:0] a[3], input [2:0] av, output logic signed [31:0] o[3], output logic [2:0] ov);
 logic signed [7:0] w[3][3], ar[3][3]; logic signed [31:0] ps[3][3]; logic v[3][3];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int r=0;r<3;r++) for (int c=0;c<3;c++) begin w[r][c]<=0; ar[r][c]<=0; ps[r][c]<=0; v[r][c]<=0; end end else for (int r=0;r<3;r++) for (int c=0;c<3;c++) begin
   if (ld) w[r][c] <= r==0 ? wi[c] : w[r-1][c]; ar[r][c] <= c==0 ? a[r] : ar[r][c-1]; v[r][c] <= c==0 ? av[r] : v[r][c-1]; if (c==0 ? av[r] : v[r][c-1]) ps[r][c] <= (r==0 ? 0 : ps[r-1][c]) + w[r][c]*(c==0 ? a[r] : ar[r][c-1]); end
 always_comb for (int c=0;c<3;c++) begin o[c]=ps[2][c]; ov[c]=v[2][c]; end endmodule
