module ch_e_z_child(output [7:0] o, input [7:0] i, input en); assign o = en ? i : 8'bz; endmodule
module e_z_child(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); wire [7:0] x; ch_e_z_child u(x, d, a); always @(posedge clk) begin q <= ~x; p <= x; end endmodule
