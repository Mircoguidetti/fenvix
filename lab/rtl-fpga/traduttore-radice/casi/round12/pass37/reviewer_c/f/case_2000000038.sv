//C clk=2
typedef struct packed {logic v; logic [7:0] d;} s_case_2000000038;
module case_2000000038(input logic clk, rst_n, input logic [1:0] ra, rb, input logic [1:0] ca, cb, input logic [7:0] d, e, input logic [127:0] w, input logic [3:0] m, input logic s, z, output logic [127:0] o, output logic [127:0] p, output logic [15:0] x);
localparam int R=4, C=4, W=8;
logic [W-1:0] t0 [R][C];
logic [W-1:0] q0 [R][C];
logic [7:0] tmp;
always_comb begin tmp = '0;
t0 = '{default:'0};
for (int i0=0;i0<R;i0++) for (int j0=0;j0<C;j0++) begin for (int j1=0;j1<C;j1++) for (int i1=0;i1<R;i1++) begin t0[1][(j1+1)%C] = (^t0[rb][(ca+j1)%C] ? e : t0[R-1-i1][ca]); end end
for (int i2=R-1;i2>=0;i2--) for (int j2=0;j2<C;j2++) begin if (t0[3][j2] > e) begin t0[rb][0] = e; t0[i2][(j2+1)%C][7:4] = (q0[(ra+i2)%R][C-1-j2] & W'(i2+j2*3)); end else begin t0[(ra+i2)%R][2] = (t0[ra][(j2^1)%C] & t0[i2][C-1-j2]); end end
end
always_ff @(posedge clk) if (!rst_n)
begin
q0 <= '{default:'0};
end else begin
q0[1][2] <= (q0[1][(2^1)%C] & t0[R-1-1][2]);
for (int i3=0;i3<R;i3++) begin if (z) begin q0[1][3] <= (t0[i3][3] | q0[0][3]); end q0[R-1-i3][ca][7] <= (t0[i3][cb] & t0[i3][3]); end
end
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign o[(a*C+b)*W +: W] = t0[a][b];
for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign p[(a*C+b)*W +: W] = q0[a][b];
assign x = t0[0][ca] + t0[R-1-0][0];
endmodule
