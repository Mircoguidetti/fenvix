typedef struct packed {logic v; logic [1:0] x, y; logic [31:0] d;} flit_t;
module rt #(parameter X=0,Y=0)(input clk, rst_n, input flit_t [4:0] i, output logic [4:0] cr, output flit_t [4:0] o, input [4:0] rd);
 flit_t [4:0][3:0] q; logic [4:0][2:0] n; logic [4:0][2:0] dst; logic [4:0] pop; flit_t [4:0] on;
 always_comb begin pop='0; on='0; for (int p=0;p<5;p++) begin dst[p] = q[p][0].x > X ? 1 : q[p][0].x < X ? 2 : q[p][0].y > Y ? 3 : q[p][0].y < Y ? 4 : 0; cr[p] = n[p] < 3; end
  for (int o_=0;o_<5;o_++) for (int p=0;p<5;p++) if (!on[o_].v && n[p]!=0 && dst[p]==o_ && rd[o_]) begin on[o_]=q[p][0]; on[o_].v=1; pop[p]=1; end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin n<='0; q<='0; o<='0; end else begin o<=on; for (int p=0;p<5;p++) begin automatic logic [2:0] m = n[p]; if (pop[p]) begin for (int k=0;k<3;k++) q[p][k]<=q[p][k+1]; m=m-1; end if (i[p].v) begin q[p][m[1:0]]<=i[p]; m=m+1; end n[p]<=m; end end endmodule
module mesh(input clk, rst_n, input flit_t [3:0] inj, output flit_t [3:0] ej, input [3:0] er);
 flit_t [3:0][3:0][4:0] li, lo; logic [3:0][3:0][4:0] c, r;
 for (genvar x=0;x<4;x++) begin:gx for (genvar y=0;y<4;y++) begin:gy rt #(.X(x),.Y(y)) u(.clk,.rst_n,.i(li[x][y]),.cr(c[x][y]),.o(lo[x][y]),.rd(r[x][y]));
  if (y==0) begin assign li[x][y][0]=inj[x]; assign ej[x]=lo[x][y][0]; assign r[x][y][0]=er[x]; end else begin assign li[x][y][0]='0; assign r[x][y][0]=1; end
  if (x<3) begin assign li[x][y][1]=lo[x+1][y][2]; assign r[x][y][1]=c[x+1][y][2]; end else begin assign li[x][y][1]='0; assign r[x][y][1]=1; end
  if (x>0) begin assign li[x][y][2]=lo[x-1][y][1]; assign r[x][y][2]=c[x-1][y][1]; end else begin assign li[x][y][2]='0; assign r[x][y][2]=1; end
  if (y<3) begin assign li[x][y][3]=lo[x][y+1][4]; assign r[x][y][3]=c[x][y+1][4]; end else begin assign li[x][y][3]='0; assign r[x][y][3]=1; end
  if (y>0) begin assign li[x][y][4]=lo[x][y-1][3]; assign r[x][y][4]=c[x][y-1][3]; end else begin assign li[x][y][4]='0; assign r[x][y][4]=1; end
 end end endmodule
