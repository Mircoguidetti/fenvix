module c(input [3:0] a, output [3:0] y); assign y = a + g17_upward_ref.K; endmodule
module g17_upward_ref(input clk, input [3:0] a, output reg [3:0] q); localparam K = 3; wire [3:0] y; c u(a, y); always @(posedge clk) q <= y; endmodule
