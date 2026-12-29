module t(input logic clk, input logic signed [7:0] a, input logic [7:0] u, input logic signed [3:0] c, input logic s, output logic signed [15:0] y1,y2,y3,y4,y5,y6, output logic [15:0] y7, y8);
 always_ff @(posedge clk) begin y1 <= s ? a : u; y2 <= s ? a : c; y3 <= {a} + c; y4 <= a[7:0] * c; y5 <= (a + c) >>> 1; y6 <= -c ** 2; y7 <= a >>> c[1:0]; y8 <= (s ? a : 8'sd3) >>> u[2:0]; end
endmodule
