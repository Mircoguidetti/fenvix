//C clk=2
typedef struct packed {logic v; logic [3:0] d;} s_case_2000000189;
module case_2000000189(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [2:0] ca, cb, input logic [3:0] d, e, input logic [127:0] w, input logic [7:0] m, input logic s, z, output logic [127:0] o, output logic [127:0] p, output logic [11:0] x);
localparam int R=4, C=8, W=4;
logic [R-1:0][C-1:0][W-1:0] t0;
logic [R-1:0][C-1:0][W-1:0] q0;
logic [3:0] tmp;
always_comb begin tmp = '0;
t0 = w;
for (int i0=0;i0<R;i0++) for (int j0=C-1;j0>=0;j0--) begin for (int i1=0;i1<R;i1++) for (int j1=C-1;j1>=0;j1--) begin t0[ra][cb][3:2] = (W'(i1+j1*3) & t0[ra][(j1^1)%C]); t0[(i1+1)%R][C-1-j1] = q0[(ra+i1)%R][ca]; end end
t0[ra][C-1-6][2] = q0[1][(6+1)%C];
t0[ra][(6+1)%C][3:2] = (q0[(1+1)%R][cb] & W'(1+6*3));
end
always_ff @(posedge clk) begin
automatic logic [R-1:0][C-1:0][W-1:0] h = q0;
automatic logic [3:0] tmp;
for (int i2=0;i2<R;i2++) begin for (int i3=0;i3<R;i3++) for (int j3=0;j3<C;j3++) begin h[R-1-i3][1] = e; h[i3][j3] = q0[ra][cb]; end for (int i4=R-1;i4>=0;i4--) for (int j4=C-1;j4>=0;j4--) begin h[(ra+i4)%R][3] = W'(i4+j4*3); h[(i4+1)%R][j4] = q0[rb][(ca+j4)%C]; end end
h[(ra+1)%R][4][3:2] = e;
for (int i5=0;i5<R;i5++) for (int j5=C-1;j5>=0;j5--) begin for (int i6=R-1;i6>=0;i6--) for (int j6=C-1;j6>=0;j6--) begin h[i6][cb][0] = q0[rb][(j6^1)%C]; h[0][C-1-j6][0] = (s ? t0[(i6+1)%R][ca] : e); end h[2][2] = (h[i5][C-1-j5] > e ? h[2][ca] : t0[1][5]); end
q0 <= h;
end
assign o = t0;
assign p = q0;
assign x = t0[1][0] + q0[ra][4];
endmodule
