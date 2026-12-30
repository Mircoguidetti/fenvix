// a grid of 32 x 32 cells (weights kept in place), its next state in packed structures: each cell works on its own fields when it has something valid
module pg(input clk, rst, ld, input [31:0] en, clr, input [31:0][7:0] a, w, input [31:0][31:0] pi, input [5:0] r, c, output logic [31:0] y);
 typedef struct packed {logic v; logic [7:0] h, u; logic [31:0] s;} pe_t; pe_t [31:0][31:0] q, n;
 always_comb begin n = q; for (int i=0;i<32;i++) for (int j=0;j<32;j++) begin
   if (ld) n[i][j].u = i==0 ? w[j] : q[(i+31)%32][j].u;
   else if (en[i]) begin
     n[i][j].v = j==0 ? 1'b1 : q[i][(j+31)%32].v; n[i][j].h = j==0 ? a[i] : q[i][(j+31)%32].h;
     if (n[i][j].v) n[i][j].s = (i==0 ? pi[j] : q[(i+31)%32][j].s) + n[i][j].h * n[i][j].u;
     if (n[i][j].s[31] && clr[j]) n[i][j].s = '0;
   end end end
 always_ff @(posedge clk) if (rst) q <= '0; else q <= n; assign y = q[r][c].s; endmodule
