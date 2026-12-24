module c #(parameter W = 4)(input [W-1:0] a, input en, output [W-1:0] y); assign y = en ? a : ~a; endmodule
module g21_nested_mod_port_const(input clk, input [3:0] a, output reg [15:0] q); wire [3:0] x; wire [8:0] z; wire [2:0] v; c u(.a(4'd9), .en(1), .y(x)); c #(9) w(.a(-1), .en(a), .y(z)); c #(3) k(.a('1), .en(1'b0), .y(v)); always @(posedge clk) q <= {x, z, v} + a; endmodule
