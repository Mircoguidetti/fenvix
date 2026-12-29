//C clk=2
typedef struct packed {logic v; logic [3:0] d;} s_case_2000000017;
module case_2000000017(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [2:0] ca, cb, input logic [3:0] d, e, input logic [127:0] w, input logic [7:0] m, input logic s, z, output logic [127:0] o, output logic [127:0] p, output logic [11:0] x);
localparam int R=4, C=8, W=4;
s_case_2000000017 t0 [R][C];
logic [R-1:0][C-1:0][W-1:0] t1;
logic [R-1:0][C-1:0][W-1:0] q0;
logic [R*C*W-1:0] q1;
logic [3:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t1 = w;
for (int i0=0;i0<R;i0++) for (int j0=C-1;j0>=0;j0--) begin for (int j1=0;j1<C;j1++) for (int i1=0;i1<R;i1++) begin t0[i1][C-1-j1].d = q1[((ra)*C+(cb))*W +: W]; end end
for (int i2=0;i2<R;i2++) for (int j2=C-1;j2>=0;j2--) begin for (int i3=R-1;i3>=0;i3--) for (int j3=0;j3<C;j3++) begin t1[i3][j3] = e; t1[R-1-i3][(j3+1)%C][3:2] = e; end for (int j4=C-1;j4>=0;j4--) for (int i4=0;i4<R;i4++) begin t1[(ra+i4)%R][j4] = (t1[ra][C-1-j4] - q0[i4][4]); end end
for (int j5=0;j5<C;j5++) for (int i5=R-1;i5>=0;i5--) begin for (int j6=C-1;j6>=0;j6--) for (int i6=0;i6<R;i6++) begin t1[3][4] = (q1[((R-1-i6)*C+((ca+j6)%C))*W +: W] + q0[rb][7]); t1[i6][j6][3:2] = (q0[(ra+i6)%R][(j6+1)%C] + t1[rb][C-1-j6]); end if (t1[R-1-i5][ca] > e) begin t1[i5][(j5+1)%C] = (q0[R-1-i5][cb] + q1[((ra)*C+(ca))*W +: W]); end else begin t1[(i5+1)%R][j5][1] = (q0[ra][0] | t1[ra][0]); end end
for (int i7=0;i7<R;i7++) for (int j7=0;j7<C;j7++) begin if (t0[(ra+i7)%R][ca].d < t0[(i7+1)%R][1].d) begin tmp = t0[(ra+i7)%R][ca].d; t0[(ra+i7)%R][ca].d = t0[(i7+1)%R][1].d; t0[(i7+1)%R][1].d = tmp; end t0[(i7+1)%R][(ca+j7)%C].d = (q1[((i7)*C+(C-1-j7))*W +: W] - q0[(i7+1)%R][ca]); end
end
always_ff @(posedge clk) if (!rst_n)
begin
q0 <= '0;
q1 <= '0;
end else begin
for (int i8=0;i8<R;i8++) begin q1[((rb)*C+(ca))*W +: W] <= (z ? t0[i8][5].d : d); for (int i9=0;i9<R;i9++) begin q0[rb][(ca+0)%C] <= d; q1[((1)*C+(0))*W +: W] <= (q0[ra][7] + d); end end
for (int i10=0;i10<R;i10++) for (int j10=0;j10<C;j10++) begin q0[(ra+i10)%R][j10] <= (q0[i10][cb] ^ q0[ra][(ca+j10)%C]); end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t0[a][b].d;
assign p = q0;
assign x = q1[((rb)*C+(cb))*W +: W] + t1[0][0];
endmodule
