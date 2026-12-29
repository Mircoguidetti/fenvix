//C clk=2
typedef struct packed {logic v; logic [1:0] d;} s_case_2000000199;
module case_2000000199(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [2:0] ca, cb, input logic [1:0] d, e, input logic [63:0] w, input logic [7:0] m, input logic s, z, output logic [63:0] o, output logic [63:0] p, output logic [9:0] x);
localparam int R=4, C=8, W=2;
logic [0:R-1][0:C-1][W-1:0] t0;
logic [W-1:0] t1 [R][C];
s_case_2000000199 q0 [R][C];
logic [R*C*W-1:0] q1;
logic [1:0] tmp;
always_comb begin tmp = '0;
t0 = '0;
t1 = '{default:'0};
if (t0[rb][4] < t0[rb][ca]) begin tmp = t0[rb][4]; t0[rb][4] = t0[rb][ca]; t0[rb][ca] = tmp; end
t1[rb][C-1-4] = (4 < ca ? q0[2][cb].d : e);
end
always_ff @(posedge clk) begin
automatic logic [R-1:0][C-1:0][W-1:0] h = w;
automatic logic [1:0] tmp;
h[rb][ca][0] = (h[(0+1)%R][(2^1)%C] & t0[(0+1)%R][C-1-2]);
if (h[ra][2] > h[0][C-1-2]) begin tmp = h[ra][2]; h[ra][2] = h[0][C-1-2]; h[0][C-1-2] = tmp; end
h[0][(ca+2)%C] = (W'(0+2*3) + t0[R-1-0][C-1-2]);
q0[rb][2].d <= W'(2+7*3);
for (int i0=R-1;i0>=0;i0--) begin q0[i0][(3+1)%C].d[1:1] <= (W'(i0+3*3) ^ h[(ra+i0)%R][(3^1)%C]); end
q1[((2)*C+(6))*W +: W] <= d;
if (t0[R-1-2][(ca+3)%C] > e) begin q1[((0)*C+(3))*W +: W] <= (e - q1[((R-1-2)*C+((3^1)%C))*W +: W]); q1[((2)*C+(ca))*W +: W] <= t1[ra][cb]; end else begin q1[((R-1-2)*C+(3))*W +: W] <= h[rb][3]; end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t1[a][b];
assign p = q1;
assign x = t1[0][(ca+0)%C] + q1[((0)*C+(0))*W +: W];
endmodule
