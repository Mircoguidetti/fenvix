//C clk=2
typedef struct packed {logic v; logic [15:0] d;} s_case_2000000042;
module case_2000000042(input logic clk, rst_n, input logic [2:0] ra, rb, input logic [1:0] ca, cb, input logic [15:0] d, e, input logic [319:0] w, input logic [3:0] m, input logic s, z, output logic [319:0] o, output logic [319:0] p, output logic [23:0] x);
localparam int R=5, C=4, W=16;
logic [W-1:0] t0 [R][C];
logic [C-1:0][W-1:0] q0 [R];
logic [15:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
t0[(4+1)%R][3] = (ra == 3'(4) ? W'(4+2*3) : q0[(ra+4)%R][ca]);
if (t0[(4+1)%R][2] > t0[4][(2+1)%C]) begin tmp = t0[(4+1)%R][2]; t0[(4+1)%R][2] = t0[4][(2+1)%C]; t0[4][(2+1)%C] = tmp; end
if (s) begin if (2 < ca) begin t0[4][(2^1)%C] = d; t0[(ra+4)%R][cb] = (2 < ca ? e : t0[ra][cb]); end else begin t0[ra][1][15:8] = (W'(4+2*3) | q0[ra][(2^1)%C]); end end
for (int j0=0;j0<C;j0++) for (int i0=R-1;i0>=0;i0--) begin for (int j1=C-1;j1>=0;j1--) for (int i1=R-1;i1>=0;i1--) begin t0[4][cb] = t0[R-1-i1][(j1^1)%C]; end end
end
always_ff @(posedge clk or negedge rst_n) if (!rst_n)
begin
q0 <= '{default:'0};
end else begin
q0[3][3] <= W'(4+1*3);
for (int i2=0;i2<R;i2++) for (int j2=C-1;j2>=0;j2--) begin if (s) begin q0[rb][C-1-j2] <= d; q0[(i2+1)%R][0] <= (^t0[(ra+i2)%R][(j2^1)%C] ? e : e); end else begin q0[i2][C-1-j2][15:8] <= (t0[rb][C-1-j2] + e); end end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t0[a][b];
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b];
assign x = q0[rb][(0+1)%C] + t0[R-1-0][0];
endmodule
