module align(input [63:0] radix, input [5:0] lg, input [63:0] a, output [63:0] base); wire [63:0] sz=radix**lg; assign base=a & ~(sz-1); endmodule
module t(input clk, input [5:0] lg, input [63:0] a, output logic [63:0] h); wire [63:0] x; align u(.radix(64'd2),.lg,.a,.base(x)); always_ff @(posedge clk) h<=x; endmodule
