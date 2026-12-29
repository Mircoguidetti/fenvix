//C clk=2
typedef struct packed {logic v; logic [1:0] d;} s_case_2000000040;
module case_2000000040(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [2:0] ca, cb, input logic [1:0] d, e, input logic [63:0] w, input logic [7:0] m, input logic s, z, output logic [63:0] o, output logic [63:0] p, output logic [9:0] x);
localparam int R=4, C=8, W=2;
logic [W-1:0] t0 [R][C];
logic [C-1:0][W-1:0] t1 [R];
s_case_2000000040 q0 [R][C];
logic [1:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t1 = '{default:'0};
for (int i0=R-1;i0>=0;i0--) for (int j0=0;j0<C;j0++) begin for (int i1=0;i1<R;i1++) for (int j1=0;j1<C;j1++) begin t0[i1][(j1+1)%C][0] = W'(i1+j1*3); end if (ra == 2'(i0)) begin t0[0][cb] = (t1[i0][(ca+j0)%C] | t1[R-1-i0][(j0+1)%C]); end end
for (int j2=C-1;j2>=0;j2--) begin for (int j3=0;j3<C;j3++) for (int i3=R-1;i3>=0;i3--) begin t1[i3][ca][1:1] = (t0[i3][(j3^1)%C] - t0[i3][j3]); t1[(ra+i3)%R][j3] = t0[ra][(j3^1)%C]; end end
t0[0][cb] = q0[rb][(4+1)%C].d;
end
always_ff @(posedge clk) if (!rst_n)
begin
q0 <= '{default:'0};
end else begin
q0[(ra+3)%R][C-1-6].d <= (q0[3][(ca+6)%C].d + e);
for (int i4=R-1;i4>=0;i4--) begin q0[ra][4].d <= q0[ra][2].d; if (2 < ca) begin q0[(ra+i4)%R][ca].d[1:1] <= t0[rb][(2^1)%C]; q0[(i4+1)%R][2].d[1] <= (W'(i4+2*3) - q0[(i4+1)%R][3].d); end else begin q0[(ra+i4)%R][(ca+2)%C].d <= (ra == 2'(i4) ? t0[(i4+1)%R][cb] : q0[i4][ca].d); end end
for (int i5=0;i5<R;i5++) begin if (7 < ca) begin q0[R-1-i5][7].d[0] <= (t1[rb][(7+1)%C] | e); end else begin q0[i5][(7+1)%C].d <= (s ? q0[ra][7].d : W'(i5+7*3)); end q0[ra][(ca+7)%C].d <= (t1[0][(ca+7)%C] & t0[(i5+1)%R][0]); end
for (int j6=C-1;j6>=0;j6--) begin q0[2][j6].d <= (q0[R-1-3][(j6^1)%C].d ^ t0[R-1-3][(ca+j6)%C]); end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t1[a][b];
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b].d;
assign x = t1[ra][(ca+0)%C] + t1[(0+1)%R][(0^1)%C];
endmodule
