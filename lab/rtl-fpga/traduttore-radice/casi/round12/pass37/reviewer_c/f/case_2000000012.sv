//C clk=2
typedef struct packed {logic v; logic [7:0] d;} s_case_2000000012;
module case_2000000012(input logic clk, rst_n, input logic [0:0] ra, rb, input logic [1:0] ca, cb, input logic [7:0] d, e, input logic [47:0] w, input logic [2:0] m, input logic s, z, output logic [47:0] o, output logic [47:0] p, output logic [15:0] x);
localparam int R=2, C=3, W=8;
logic [W-1:0] t0 [R][C];
logic [R-1:0][C-1:0][W-1:0] t1;
logic [W-1:0] q0 [R][C];
logic [7:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t1 = '0;
t1[rb][2] = (m[(ca+1)%C] ? q0[rb][(1^1)%C] : d);
if (t1[R-1-0][(ca+1)%C] > t1[rb][1]) begin tmp = t1[R-1-0][(ca+1)%C]; t1[R-1-0][(ca+1)%C] = t1[rb][1]; t1[rb][1] = tmp; end
for (int i0=0;i0<R;i0++) for (int j0=0;j0<C;j0++) begin for (int i1=0;i1<R;i1++) for (int j1=0;j1<C;j1++) begin t0[i1][ca][2] = (W'(i1+j1*3) & d); t0[0][j1] = e; end t0[(ra+i0)%R][(ca+j0)%C] = (d ^ t1[ra][j0]); end
for (int i2=R-1;i2>=0;i2--) for (int j2=0;j2<C;j2++) begin t1[ra][ca] = q0[rb][(j2^1)%C]; end
end
always_ff @(posedge clk) begin
automatic logic [R-1:0][C-1:0][W-1:0] h = w;
automatic logic [7:0] tmp;
h[1][0] = (s ? t0[(ra+0)%R][0] : t1[0][0]);
h[0][(0^1)%C][7:4] = (h[(ra+0)%R][(0^1)%C] | W'(0+0*3));
for (int i3=0;i3<R;i3++) for (int j3=C-1;j3>=0;j3--) begin h[(i3+1)%R][0] = (e | d); for (int j4=0;j4<C;j4++) begin h[ra][C-1-j4] = (m[2] ? W'(0+j4*3) : t0[0][1]); end end
q0[R-1-1][cb] <= e;
if (2 < ca) begin q0[(ra+1)%R][(ca+2)%C] <= t1[0][ca]; end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t0[a][b];
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b];
assign x = t0[0][(ca+0)%C] + t1[R-1-0][(0^1)%C];
endmodule
