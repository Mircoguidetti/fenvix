module clog(input [15:0] a, output [4:0] o, output [31:0] p); assign o = $clog2(a); assign p = $clog2(a) + 1; endmodule
module clog3(input clk, input [15:0] a, output reg [4:0] o); always @(posedge clk) o <= $clog2(a); endmodule
