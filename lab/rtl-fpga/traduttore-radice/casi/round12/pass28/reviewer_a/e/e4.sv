//C clk=2
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module mid #(parameter W = 1)(input clk, input [7:0] a, input g, output logic [7:0] q); logic v; if (W) begin : A assign v = g; end else begin : B always_ff @(posedge clk) v <= g; end sub s(.clk, .en(v), .a, .q); endmodule
module e4(input clk, input rst, input [7:0] a, output [7:0] y, z);
 mid #(1) m1(.clk, .g(a[0]), .a, .q(y)); mid #(0) m2(.clk, .g(a[1]), .a(~a), .q(z));
endmodule
