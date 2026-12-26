//# s4
module t (input clk, input [15:0] a, output [15:0] o); wire [7:0] x = a[15:8]; 
generate if (1) begin: g assign o[7:0] = x; 
wire [7:0] x = a[7:0]; assign o[15:8] = x; end endgenerate endmodule
