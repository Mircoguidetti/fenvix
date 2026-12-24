module ch_z25(output o, input en, input v); bufif1 g(o, v, en); endmodule
module z25(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); wire x; ch_z25 u(x, a, b); always @(posedge clk) begin q <= x === 1'bz; p <= x; end endmodule
