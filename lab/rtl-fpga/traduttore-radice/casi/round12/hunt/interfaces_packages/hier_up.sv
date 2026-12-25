module hu(input clk, output logic [3:0] o); always_ff @(posedge clk) o <= hier_up.k + o; endmodule
module hier_up(input clk, input [3:0] a, output [3:0] o); wire [3:0] k = a ^ 4'd5; hu u(clk, o); endmodule
