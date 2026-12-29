//C clk=2
typedef struct packed {logic v; logic [0:0] d;} s_case_2000000007;
module case_2000000007(input logic clk, rst_n, input logic [0:0] ra, rb, input logic [2:0] ca, cb, input logic [0:0] d, e, input logic [15:0] w, input logic [7:0] m, input logic s, z, output logic [15:0] o, output logic [15:0] p, output logic [8:0] x);
localparam int R=2, C=8, W=1;
logic [W-1:0] t0 [R][C];
s_case_2000000007 t1 [R][C];
logic [C-1:0][W-1:0] t2 [R];
logic [R*C*W-1:0] q0;
logic [R-1:0][C-1:0][W-1:0] q1;
logic [R-1:0][C-1:0][W-1:0] q2;
logic [0:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t1 = '{default:'0};
t2 = '{default:'0};
for (int i0=R-1;i0>=0;i0--) begin for (int i1=R-1;i1>=0;i1--) begin t1[rb][6].d = e; end end
if (m[(0^1)%C]) begin t0[1][0] = e; end
end
always_ff @(posedge clk) begin
automatic logic [R*C*W-1:0] h = q0;
automatic logic [0:0] tmp;
h[((0)*C+((6+1)%C))*W +: W] = t0[R-1-0][(ca+6)%C];
if (z) begin if (ra == 1'(0)) begin h[((R-1-0)*C+((6^1)%C))*W +: W] = q2[R-1-0][ca]; h[((0)*C+(cb))*W +: W] = q0[(((0+1)%R)*C+(ca))*W +: W]; end end else begin h[((0)*C+((6^1)%C))*W +: W] = (W'(0+6*3) & q0[(((0+1)%R)*C+(6))*W +: W]); end
for (int j2=0;j2<C;j2++) for (int i2=0;i2<R;i2++) begin if (m[5]) begin h[(((ra+i2)%R)*C+(cb))*W +: W] = e; h[((rb)*C+((j2^1)%C))*W +: W] = e; end else begin h[((1)*C+(j2))*W +: W] = q0[((i2)*C+((j2^1)%C))*W +: W]; end end
q0 <= h;
for (int i3=0;i3<R;i3++) begin q1[(ra+i3)%R][4] <= (^q2[ra][4] ? W'(i3+4*3) : e); end
for (int i4=0;i4<R;i4++) for (int j4=0;j4<C;j4++) begin q1[rb][(j4+1)%C] <= h[((i4)*C+(cb))*W +: W]; q1[ra][C-1-j4] <= t2[i4][(j4+1)%C]; end
for (int i5=0;i5<R;i5++) for (int j5=0;j5<C;j5++) begin q2[R-1-i5][(j5+1)%C] <= (ra == 1'(i5) ? q2[R-1-i5][C-1-j5] : q0[((ra)*C+((j5+1)%C))*W +: W]); q2[i5][cb] <= q0[((R-1-i5)*C+(C-1-j5))*W +: W]; end
q2[0][1] <= t2[(ra+0)%R][1];
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t0[a][b];
assign p = q0;
assign x = q0[((0)*C+(C-1-0))*W +: W] + t2[0][0];
endmodule
