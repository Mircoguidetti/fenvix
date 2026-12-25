module cell_(input clk, rst, input [7:0] l, u, output reg [7:0] r, d); always @(posedge clk or posedge rst) if (rst) {r, d} <= 0; else begin r <= l + (u & 8'h0f); d <= u ^ {l[3:0], l[7:4]}; end endmodule
module w5(input clk, rst, input [31:0] a, b, output [31:0] x, y); wire [7:0] h [0:3][0:4]; wire [7:0] v [0:4][0:3];
 genvar i, j; generate for (i=0;i<4;i=i+1) begin : I assign h[i][0] = a[8*i +: 8], v[0][i] = b[8*i +: 8], x[8*i +: 8] = h[i][4], y[8*i +: 8] = v[4][i];
 for (j=0;j<4;j=j+1) begin : J cell_ c(clk, rst, h[i][j], v[i][j], h[i][j+1], v[i+1][j]); end end endgenerate endmodule
