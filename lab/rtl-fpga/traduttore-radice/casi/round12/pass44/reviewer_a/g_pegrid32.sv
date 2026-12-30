module pe(input clk, rst_n, en, ld, bk, input signed [7:0] a, b, input signed [23:0] s, output logic signed [7:0] ao, bo, output logic signed [23:0] so);
 logic signed [1:0][7:0] w; always_ff @(posedge clk) if (ld) w[~bk] <= b; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ao<=0; bo<=0; so<=0; end else if (en) begin ao<=a; bo<=b; so<= s + a*$signed(w[bk]); end endmodule
module pegrid(input clk, rst_n, en, bk, input [31:0] ld, input signed [31:0][7:0] a, b, output logic signed [31:0][23:0] o);
 logic signed [32:0][32:0][7:0] h, v; logic signed [32:0][31:0][23:0] s;
 for (genvar i=0;i<32;i++) begin:gi assign h[i][0]=a[i]; assign v[0][i]=b[i]; assign s[0][i]='0; assign o[i]=s[32][i]; for (genvar j=0;j<32;j++) begin:gj
  pe u(.clk,.rst_n,.en,.ld(ld[i]),.bk,.a(h[i][j]),.b(v[i][j]),.s(s[i][j]),.ao(h[i][j+1]),.bo(v[i+1][j]),.so(s[i+1][j])); end end endmodule
