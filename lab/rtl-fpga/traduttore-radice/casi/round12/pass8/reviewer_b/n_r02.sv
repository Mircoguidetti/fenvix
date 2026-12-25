module napot(input [63:0] radix, input [5:0] lg, input [63:0] a, output hit); wire [63:0] sz=radix**lg; assign hit=(a & ~(sz-1))==64'h8000_0000_0000; endmodule
module t(input clk, input [5:0] lg, input [63:0] a, output logic h); wire x; napot u(.radix(64'd2),.lg,.a,.hit(x)); always_ff @(posedge clk) h<=x; endmodule
