//C clk=2
typedef struct packed {logic v; logic [0:0] d;} s_case_2000000133;
module case_2000000133(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [2:0] ca, cb, input logic [0:0] d, e, input logic [31:0] w, input logic [7:0] m, input logic s, z, output logic [31:0] o, output logic [31:0] p, output logic [8:0] x);
localparam int R=4, C=8, W=1;
logic [R-1:0][C-1:0][W-1:0] t0;
logic [0:R-1][0:C-1][W-1:0] t1;
s_case_2000000133 t2 [R][C];
logic [W-1:0] q0 [R][C];
logic [R-1:0][C-1:0][W-1:0] q1;
logic [0:0] tmp;
always_comb begin tmp = '0;
t0 = w;
t1 = w;
t2 = '{default:'0};
for (int i0=R-1;i0>=0;i0--) begin t2[i0][ca].d = (m[3] ? d : W'(i0+1*3)); end
if (t2[rb][ca].d > t2[ra][cb].d) begin tmp = t2[rb][ca].d; t2[rb][ca].d = t2[ra][cb].d; t2[ra][cb].d = tmp; end
for (int j1=0;j1<C;j1++) for (int i1=0;i1<R;i1++) begin for (int j2=0;j2<C;j2++) for (int i2=0;i2<R;i2++) begin t0[rb][j2] = (s ? d : W'(i2+j2*3)); end for (int i3=R-1;i3>=0;i3--) for (int j3=C-1;j3>=0;j3--) begin t2[(ra+i3)%R][j3].d = (m[1] ? t2[ra][j3].d : d); t2[(i3+1)%R][(j3^1)%C].d = (W'(i3+j3*3) | q1[(i3+1)%R][(ca+j3)%C]); end end
for (int i4=0;i4<R;i4++) for (int j4=0;j4<C;j4++) begin if (t0[R-1-i4][4] < t0[ra][ca]) begin tmp = t0[R-1-i4][4]; t0[R-1-i4][4] = t0[ra][ca]; t0[ra][ca] = tmp; end end
end
always_ff @(posedge clk) begin
automatic logic [R-1:0][C-1:0][W-1:0] h = w;
automatic logic [0:0] tmp;
for (int i5=R-1;i5>=0;i5--) for (int j5=0;j5<C;j5++) begin h[ra][j5] = (d + q1[R-1-i5][(j5^1)%C]); h[i5][(j5^1)%C] = (e - t0[1][(j5+1)%C]); end
for (int i6=0;i6<R;i6++) for (int j6=0;j6<C;j6++) begin if (h[rb][C-1-j6] > h[(i6+1)%R][j6]) begin tmp = h[rb][C-1-j6]; h[rb][C-1-j6] = h[(i6+1)%R][j6]; h[(i6+1)%R][j6] = tmp; end if (m[(j6^1)%C]) begin h[(ra+i6)%R][C-1-j6] = t2[0][cb].d; h[ra][j6] = (h[ra][cb] - q0[i6][(j6+1)%C]); end else begin h[(i6+1)%R][(j6+1)%C] = W'(i6+j6*3); end end
for (int j7=C-1;j7>=0;j7--) for (int i7=R-1;i7>=0;i7--) begin q0[(i7+1)%R][ca] <= (z ? e : W'(i7+j7*3)); q0[(ra+i7)%R][ca] <= d; end
if (m[3]) begin q0[3][1] <= (q1[(3+1)%R][(ca+1)%C] & e); end
if (4 < ca) begin q1[(ra+0)%R][5] <= (d ^ d); q1[rb][ca] <= (t1[(0+1)%R][4] + e); end else begin q1[R-1-0][4] <= e; end
for (int j8=C-1;j8>=0;j8--) for (int i8=R-1;i8>=0;i8--) begin q1[(i8+1)%R][6] <= (q1[ra][(j8^1)%C] & t2[0][1].d); q1[(i8+1)%R][ca] <= d; end
end
assign o = t0;
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b];
assign x = q1[rb][C-1-0] + t0[0][0];
endmodule
