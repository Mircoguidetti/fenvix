module c #(parameter [1:0] S = 0)(input [1:0] a, output reg [3:0] y); always @* case (a) S: y = 1; S + 2'd1: y = 2; 2'd3: y = 3; default: y = 4; endcase endmodule
module n10_two_inst_case(input clk, input [1:0] a, output reg [7:0] q); wire [3:0] x, y; c u(a, x); c #(1) v(a, y); always @(posedge clk) q <= {x, y}; endmodule
