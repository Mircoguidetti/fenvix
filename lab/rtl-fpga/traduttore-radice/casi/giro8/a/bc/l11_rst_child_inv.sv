module cb(input a, output y); assign y = ~a; endmodule
module l11_rst_child_inv(input clk, input rst, input [3:0] d, output reg [3:0] q); wire a; cb u(rst, a); always @(posedge clk or negedge a) if (!a) q <= 1; else q <= d; endmodule
