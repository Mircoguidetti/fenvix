module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[16]; logic [3:0] wp; always_ff @(posedge clk or posedge rst) if (rst) wp<=0; else begin m[wp]<=a; wp<=wp+1; end always_ff @(posedge clk) y<=m[b[3:0]]; assign r=y;

endmodule
