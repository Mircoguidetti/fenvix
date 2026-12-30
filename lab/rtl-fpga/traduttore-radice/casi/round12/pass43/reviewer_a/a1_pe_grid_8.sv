// a grid of 8 x 8 cells (weights kept in place), its next state in packed structures: each cell works on its own fields when it has something valid
module pg(input clk, rst, ld, input [7:0] en, clr, input [7:0][7:0] a, w, input [7:0][31:0] pi, input [2:0] r, c, output logic [31:0] y);
 typedef struct packed {logic v; logic [7:0] h, u; logic [31:0] s;} pe_t; pe_t [7:0][7:0] q, n;
 always_comb begin n = q; for (int i=0;i<8;i++) for (int j=0;j<8;j++) begin
   if (ld) n[i][j].u = i==0 ? w[j] : q[(i+7)%8][j].u;
   else if (en[i]) begin
     n[i][j].v = j==0 ? 1'b1 : q[i][(j+7)%8].v; n[i][j].h = j==0 ? a[i] : q[i][(j+7)%8].h;
     if (n[i][j].v) n[i][j].s = (i==0 ? pi[j] : q[(i+7)%8][j].s) + n[i][j].h * n[i][j].u;
     if (n[i][j].s[31] && clr[j]) n[i][j].s = '0;
   end end end
 always_ff @(posedge clk) if (rst) q <= '0; else q <= n; assign y = q[r][c].s; endmodule
