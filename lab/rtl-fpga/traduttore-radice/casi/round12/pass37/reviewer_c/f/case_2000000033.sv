//C clk=2
typedef struct packed {logic v; logic [7:0] d;} s_case_2000000033;
module case_2000000033(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [1:0] ca, cb, input logic [7:0] d, e, input logic [95:0] w, input logic [3:0] m, input logic s, z, output logic [95:0] o, output logic [95:0] p, output logic [15:0] x);
localparam int R=3, C=4, W=8;
logic [C-1:0][W-1:0] t0 [R];
logic [W-1:0] t1 [R][C];
logic [R*C*W-1:0] q0;
logic [7:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t1 = '{default:'0};
for (int i0=R-1;i0>=0;i0--) for (int j0=0;j0<C;j0++) begin if (^t1[rb][(j0^1)%C]) begin t1[R-1-i0][j0] = (j0 < ca ? e : t0[ra][3]); end else begin t0[(ra+i0)%R][(j0^1)%C] = t1[(i0+1)%R][j0]; end for (int i1=R-1;i1>=0;i1--) for (int j1=0;j1<C;j1++) begin t1[ra][j1] = (j1 < ca ? t0[R-1-i1][C-1-j1] : t1[(ra+i1)%R][C-1-j1]); t0[R-1-i1][j1][7] = q0[((ra)*C+(j1))*W +: W]; end end
t0[1][0] = (^t0[2][ca] ? e : e);
for (int j2=C-1;j2>=0;j2--) begin if (s) begin t0[(2+1)%R][j2] = (m[2] ? W'(2+j2*3) : t0[0][j2]); end end
end
always_ff @(posedge clk or negedge rst_n) if (!rst_n)
begin
q0 <= '0;
end else begin
for (int i3=R-1;i3>=0;i3--) for (int j3=0;j3<C;j3++) begin q0[((i3)*C+(1))*W +: W] <= (ra == 2'(i3) ? t0[ra][(j3+1)%C] : e); for (int j4=0;j4<C;j4++) for (int i4=R-1;i4>=0;i4--) begin q0[((0)*C+(j4))*W +: W] <= d; q0[((R-1-i4)*C+((j4^1)%C))*W +: W] <= t0[ra][(ca+j4)%C]; end end
for (int i5=R-1;i5>=0;i5--) for (int j5=0;j5<C;j5++) begin if (z) begin q0[(((i5+1)%R)*C+(cb))*W +: W] <= t0[R-1-i5][(j5+1)%C]; q0[((R-1-i5)*C+(0))*W +: W] <= (t1[0][(j5+1)%C] + t1[i5][2]); end end
for (int j6=0;j6<C;j6++) for (int i6=R-1;i6>=0;i6--) begin if (s) begin q0[((i6)*C+(ca))*W +: W] <= (^q0[((R-1-i6)*C+((j6^1)%C))*W +: W] ? W'(i6+j6*3) : q0[((R-1-i6)*C+(ca))*W +: W]); end else begin q0[((R-1-i6)*C+(j6))*W +: W] <= e; end end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t0[a][b];
assign p = q0;
assign x = q0[(((ra+0)%R)*C+((ca+0)%C))*W +: W] + t1[0][0];
endmodule
