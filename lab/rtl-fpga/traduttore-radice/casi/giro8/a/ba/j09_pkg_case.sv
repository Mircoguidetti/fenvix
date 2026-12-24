package p; localparam logic [2:0] ADD = 3'd6, SUB = 3'd5; endpackage
module j09_pkg_case(input clk, input [2:0] op, input [7:0] a, output reg [7:0] q); always_ff @(posedge clk) case (op) p::ADD: q <= a + 1; p::SUB: q <= a - 1; default: q <= a; endcase endmodule
