//# m12
module t(input clk, input [7:0] a, output logic [31:0] o); `define M(x, y=3) ((x)*(y)) 
assign o = `M(a+1) + `M(a,5); endmodule
