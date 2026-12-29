//C clk=2
typedef struct packed {logic v; logic [0:0] d;} s_case_2000000062;
module case_2000000062(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [1:0] ca, cb, input logic [0:0] d, e, input logic [11:0] w, input logic [2:0] m, input logic s, z, output logic [11:0] o, output logic [11:0] p, output logic [8:0] x);
localparam int R=4, C=3, W=1;
logic [C-1:0][W-1:0] t0 [R];
s_case_2000000062 t1 [R][C];
logic [R*C*W-1:0] t2;
logic [W-1:0] q0 [R][C];
logic [0:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t1 = '{default:'0};
t2 = w;
if (t2[(((1+1)%R)*C+((2+1)%C))*W +: W] > e) begin for (int i0=R-1;i0>=0;i0--) for (int j0=C-1;j0>=0;j0--) begin t2[((ra)*C+(cb))*W +: W] = (W'(i0+j0*3) | d); end end else begin for (int i1=0;i1<R;i1++) begin t1[i1][2].d = (t2[((ra)*C+((ca+2)%C))*W +: W] + t1[i1][(ca+2)%C].d); end end
for (int j2=0;j2<C;j2++) begin if (m[(j2+1)%C]) begin t2[((R-1-0)*C+((j2^1)%C))*W +: W] = q0[R-1-0][j2]; t2[((0)*C+((ca+j2)%C))*W +: W] = (d - t2[(((ra+0)%R)*C+((j2^1)%C))*W +: W]); end for (int j3=C-1;j3>=0;j3--) for (int i3=R-1;i3>=0;i3--) begin t1[i3][(j3^1)%C].d = (q0[(i3+1)%R][j3] + t0[ra][j3]); t0[i3][(j3+1)%C] = (q0[0][C-1-j3] ^ e); end end
for (int j4=C-1;j4>=0;j4--) for (int i4=R-1;i4>=0;i4--) begin t1[(i4+1)%R][(ca+j4)%C].d = e; end
end
always_ff @(posedge clk) begin
automatic logic [R-1:0][C-1:0][W-1:0] h = w;
automatic logic [0:0] tmp;
if (h[(ra+2)%R][ca] > h[2][(2+1)%C]) begin tmp = h[(ra+2)%R][ca]; h[(ra+2)%R][ca] = h[2][(2+1)%C]; h[2][(2+1)%C] = tmp; end
h[3][2] = t2[((2)*C+(ca))*W +: W];
h[2][(2^1)%C] = (d + t2[((0)*C+((2+1)%C))*W +: W]);
for (int j5=C-1;j5>=0;j5--) begin q0[ra][(j5^1)%C] <= (d | W'(0+j5*3)); end
q0[R-1-2][cb] <= t1[2][0].d;
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t1[a][b].d;
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b];
assign x = t0[0][C-1-0] + t1[(ra+0)%R][cb].d;
endmodule
