//C clk=2
typedef struct packed {logic v; logic [15:0] d;} s_case_2000000073;
module case_2000000073(input logic clk, rst_n, input logic [0:0] ra, rb, input logic [2:0] ca, cb, input logic [15:0] d, e, input logic [255:0] w, input logic [7:0] m, input logic s, z, output logic [255:0] o, output logic [255:0] p, output logic [23:0] x);
localparam int R=2, C=8, W=16;
logic [W-1:0] t0 [R][C];
logic [W-1:0] t1 [R][C];
logic [R-1:0][C-1:0][W-1:0] t2;
logic [R*C*W-1:0] q0;
logic [0:R-1][0:C-1][W-1:0] q1;
logic [R-1:0][C-1:0][W-1:0] q2;
logic [15:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t1 = '{default:'0};
t2 = w;
t1[R-1-1][cb] = (q0[((0)*C+(1))*W +: W] - t1[ra][1]);
t2[rb][6][15:8] = d;
for (int i0=0;i0<R;i0++) for (int j0=0;j0<C;j0++) begin for (int j1=C-1;j1>=0;j1--) begin t1[0][(j1+1)%C][15] = (j1 < ca ? t1[0][2] : d); end end
if (^q1[ra][1]) begin for (int i2=0;i2<R;i2++) for (int j2=0;j2<C;j2++) begin t1[(i2+1)%R][ca] = (j2 < ca ? W'(i2+j2*3) : t1[rb][cb]); end if (t1[1][ca] > t1[(ra+1)%R][1]) begin tmp = t1[1][ca]; t1[1][ca] = t1[(ra+1)%R][1]; t1[(ra+1)%R][1] = tmp; end end
end
always_ff @(posedge clk) begin
automatic logic [R*C*W-1:0] h = q0;
automatic logic [15:0] tmp;
h[((ra)*C+((ca+3)%C))*W +: W] = (q1[(ra+0)%R][(3^1)%C] ^ e);
h[((rb)*C+((3+1)%C))*W +: W] = e;
q0 <= h;
for (int j3=C-1;j3>=0;j3--) for (int i3=0;i3<R;i3++) begin q1[rb][(j3^1)%C][15:8] <= q2[(ra+i3)%R][(j3+1)%C]; q1[rb][1] <= e; end
q1[rb][2] <= (0 < ca ? t0[0][ca] : e);
if (m[7]) begin q2[(1+1)%R][C-1-3] <= (z ? q1[(1+1)%R][ca] : h[((rb)*C+(3))*W +: W]); end
for (int j4=C-1;j4>=0;j4--) for (int i4=0;i4<R;i4++) begin q2[(i4+1)%R][j4][8] <= q1[i4][j4]; end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t0[a][b];
assign p = q2;
assign x = q2[(ra+0)%R][ca] + t2[(0+1)%R][ca];
endmodule
