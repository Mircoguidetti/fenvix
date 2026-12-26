package p; localparam ALL='1; localparam V={3,4}; endpackage
interface i #(parameter A=2, parameter B={A,A})(); wire [63:0] o=B; endinterface
module t(input clk, output [63:0] y,e,y1,e1,y2,e2); assign y=p::ALL; assign e=1; i k(); assign y1=k.o; assign e1={32'd2,32'd2}; assign y2=p::V; assign e2={32'd3,32'd4}; endmodule
