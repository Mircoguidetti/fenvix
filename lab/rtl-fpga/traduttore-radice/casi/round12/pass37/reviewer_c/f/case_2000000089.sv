//C clk=2
typedef struct packed {logic v; logic [7:0] d;} s_case_2000000089;
module case_2000000089(input logic clk, rst_n, input logic [2:0] ra, rb, input logic [2:0] ca, cb, input logic [7:0] d, e, input logic [319:0] w, input logic [7:0] m, input logic s, z, output logic [319:0] o, output logic [319:0] p, output logic [15:0] x);
localparam int R=5, C=8, W=8;
logic [R-1:0][C-1:0][W-1:0] t0;
logic [W-1:0] t1 [R][C];
logic [W-1:0] q0 [R][C];
logic [7:0] tmp;
always_comb begin tmp = '0;
t0 = w;
t1 = '{default:'0};
if (m[ca]) begin t1[rb][2] = q0[(0+1)%R][2]; end else begin t0[R-1-0][(2+1)%C][4] = e; end
t0[0][2] = (d - e);
end
always_ff @(posedge clk or negedge rst_n) if (!rst_n)
begin
q0 <= '{default:'0};
end else begin
q0[R-1-4][cb] <= (z ? t1[rb][(2+1)%C] : t1[ra][ca]);
if (ra == 3'(4)) begin for (int i0=0;i0<R;i0++) for (int j0=C-1;j0>=0;j0--) begin q0[rb][cb] <= (m[7] ? t1[R-1-i0][(ca+j0)%C] : W'(i0+j0*3)); q0[ra][j0][4] <= (d & W'(i0+j0*3)); end end else begin q0[4][2][6] <= t0[(4+1)%R][ca]; end
for (int i1=R-1;i1>=0;i1--) for (int j1=0;j1<C;j1++) begin for (int i2=0;i2<R;i2++) for (int j2=0;j2<C;j2++) begin q0[(i2+1)%R][cb] <= (t1[(i2+1)%R][C-1-j2] - t1[(ra+i2)%R][(j2^1)%C]); end q0[(ra+i1)%R][4][7:4] <= (s ? t1[i1][j1] : t1[1][(j1+1)%C]); end
q0[(ra+4)%R][2][6] <= (t1[4][6] + e);
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t1[a][b];
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b];
assign x = q0[rb][(0^1)%C] + q0[0][ca];
endmodule
