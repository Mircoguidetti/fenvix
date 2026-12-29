//C clk=2
typedef struct packed {logic v; logic [1:0] d;} s_case_2000000091;
module case_2000000091(input logic clk, rst_n, input logic [2:0] ra, rb, input logic [2:0] ca, cb, input logic [1:0] d, e, input logic [79:0] w, input logic [7:0] m, input logic s, z, output logic [79:0] o, output logic [79:0] p, output logic [9:0] x);
localparam int R=5, C=8, W=2;
logic [R-1:0][C-1:0][W-1:0] t0;
s_case_2000000091 q0 [R][C];
logic [1:0] tmp;
always_comb begin tmp = '0;
t0 = '0;
t0[ra][(4+1)%C] = (q0[ra][ca].d + d);
for (int i0=0;i0<R;i0++) for (int j0=0;j0<C;j0++) begin t0[R-1-i0][C-1-j0] = (j0 < ca ? W'(i0+j0*3) : q0[i0][(j0+1)%C].d); end
for (int i1=R-1;i1>=0;i1--) for (int j1=C-1;j1>=0;j1--) begin for (int j2=C-1;j2>=0;j2--) for (int i2=R-1;i2>=0;i2--) begin t0[ra][j2] = (m[4] ? t0[(i2+1)%R][j2] : t0[(ra+i2)%R][cb]); end for (int i3=0;i3<R;i3++) begin t0[i3][cb] = (q0[i3][(ca+6)%C].d - d); t0[i3][(6+1)%C][1] = t0[i3][6]; end end
end
always_ff @(posedge clk or negedge rst_n) if (!rst_n)
begin
q0 <= '{default:'0};
end else begin
for (int j4=0;j4<C;j4++) for (int i4=R-1;i4>=0;i4--) begin q0[R-1-i4][(j4^1)%C].d <= (t0[ra][j4] - q0[i4][j4].d); end
if (q0[2][cb].d > e) begin q0[4][ca].d <= (m[(ca+6)%C] ? e : q0[(ra+4)%R][cb].d); for (int i5=R-1;i5>=0;i5--) for (int j5=0;j5<C;j5++) begin q0[rb][(j5^1)%C].d <= t0[R-1-i5][cb]; end end else begin q0[4][(ca+6)%C].d[1:1] <= (t0[ra][6] & d); end
end
assign o = t0;
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b].d;
assign x = t0[0][0] + t0[0][3];
endmodule
