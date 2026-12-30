// t rst_n clk=2,sclk=4@1
// PE with weights banks double buffered, clk gating per row, scan mux, clock divider, handshake cdc pulse
module cg(input clk, input en, input se, output gclk); reg q; always @(clk or en or se) if (!clk) q <= en | se; assign gclk = q & clk; endmodule
module pulse_sync(input clka, rna, pa, input clkb, rnb, output pb, output busy); reg t, a1, a2; reg [2:0] s; always @(posedge clka or negedge rna) if (!rna) begin t<=0; a1<=0; a2<=0; end else begin if (pa & ~busy) t<=~t; a1<=s[2]; a2<=a1; end assign busy = t ^ a2; always @(posedge clkb or negedge rnb) if (!rnb) s<=0; else s<={s[1:0], t}; assign pb = s[2]^s[1]; endmodule
module t #(parameter R=4, C=4) (input clk, sclk, rst_n, se, input [R-1:0] si, output [R-1:0] so, input we, input [1:0] wr, input [C-1:0][7:0] wd, input swap, input [R-1:0] en, input [C-1:0][7:0] x, output reg [R-1:0][19:0] y, output sb, output dclk);
 reg [7:0] w [0:1][0:R-1][0:C-1]; reg bk; wire sw; pulse_sync p(.clka(sclk), .rna(rst_n), .pa(swap), .clkb(clk), .rnb(rst_n), .pb(sw), .busy(sb));
 always @(posedge clk or negedge rst_n) if (!rst_n) bk <= 0; else if (sw) bk <= ~bk;
 integer i; always @(posedge clk) if (we) for (i=0;i<C;i=i+1) w[~bk][wr][i] <= wd[i];
 reg [1:0] dv; always @(posedge clk or negedge rst_n) if (!rst_n) dv<=0; else dv<=dv+1; assign dclk = se ? clk : dv[1];
 genvar r; generate for (r=0;r<R;r=r+1) begin : row wire g; cg u(clk, en[r], se, g); reg [19:0] acc; integer k; reg signed [19:0] s; always @(*) begin s = 0; for (k=0;k<C;k=k+1) s = s + $signed(w[bk][r][k]) * $signed(x[k]); end
  always @(posedge g or negedge rst_n) if (!rst_n) acc <= 0; else if (se) acc <= {acc[18:0], si[r]}; else acc <= acc + s; assign so[r] = acc[19]; end endgenerate
 always @(posedge dclk or negedge rst_n) if (!rst_n) y <= 0; else begin y <= {row[3].acc, row[2].acc, row[1].acc, row[0].acc}; end
endmodule
