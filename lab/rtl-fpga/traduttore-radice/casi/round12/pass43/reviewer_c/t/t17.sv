module t17(input clk, rst, input [7:0] d, output wire [7:0] q); // wire array hier output reg, dff macros module with async load
 wire [7:0] c [3:0]; assign c[0] = d; genvar g; generate for (g=1; g<4; g=g+1) begin: p dffr #(8, g) f (.d(c[g-1]), .q(c[g]), .*); end endgenerate assign q = c[3]; endmodule
module dffr #(parameter W=1, RV=0)(input clk, rst, input [W-1:0] d, output reg [W-1:0] q); always @(posedge clk or posedge rst) q <= rst ? RV[W-1:0] : d; endmodule
