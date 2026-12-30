// top k2a
// top k2b
// top k2c
// top k2d
// top k2e
// top k2f
module k2a #(parameter N=3)(input logic clk,rst_n,en, input logic [N-1:0][7:0] a,b, output logic [N-1:0][19:0] o); logic signed [7:0] h [N][N+1]; logic signed [7:0] v [N+1][N]; logic signed [19:0] s [N][N];
 always_comb for (int i=0;i<N;i++) begin h[i][0]=a[i]; v[0][i]=b[i]; end
 for (genvar r=0;r<N;r++) for (genvar c=0;c<N;c++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h[r][c+1]<='0; v[r+1][c]<='0; s[r][c]<='0; end else if (en) begin h[r][c+1]<=h[r][c]; v[r+1][c]<=v[r][c]; s[r][c]<=s[r][c]+h[r][c]*v[r][c]; end
 for (genvar i=0;i<N;i++) assign o[i]=s[i][N-1-i]; endmodule
module k2b(input logic clk,rst, input logic [7:0] d, output logic [7:0] q, output logic [4:0] vo, input logic vi); logic [4:0][7:0] p; logic [4:0] v; assign p[0]=d, v[0]=vi; always_ff @(posedge clk) if (rst) v[4:1]<='0; else v[4:1]<=v[3:0]; always_ff @(posedge clk) for (int i=1;i<5;i++) if (v[i-1]) p[i]<=p[i-1]+8'(i); assign q=p[4], vo=v; endmodule
module k2c(input logic clk, input logic [7:0] d, input logic [1:0] s, output logic [7:0] q); struct packed {logic [7:0] w; logic [7:0] r;} x; assign x.w=d^x.r; always_ff @(posedge clk) begin x.r<=x.w+8'd3; q<=s[0]?x.w:x[15-:8]; end endmodule
module k2d(input logic clk, input logic en, input logic [3:0] d, output logic [3:0][3:0] t, output logic g); always_comb t[0]=en?d:t[3]; always_ff @(posedge clk) t[3:1]<=t[2:0]; assign g=^t; endmodule
module k2e(input logic clk, input logic [1:0][3:0] ck_d, output logic [2:0] c, output logic [3:0] n); assign c[0]=clk; always_ff @(posedge c[0]) c[1]<=~c[1]; always_ff @(posedge c[1]) c[2]<=~c[2]; always_ff @(posedge c[2]) n<=n+ck_d[0]; endmodule
module k2f(input logic clk,rst_n, input logic [15:0] d, output logic [3:0][15:0] y); logic [15:0] st [0:4]; genvar i; generate assign st[0]=d; for (i=0;i<4;i=i+1) begin : s if (i[0]) always @(posedge clk or negedge rst_n) if (!rst_n) st[i+1]<=16'd0; else st[i+1]<={st[i][0],st[i][15:1]}; else assign st[i+1]=st[i]^(st[i]<<3); assign y[i]=st[i+1]; end endgenerate endmodule
