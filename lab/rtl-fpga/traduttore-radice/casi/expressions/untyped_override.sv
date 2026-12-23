package pk; localparam K = '1; localparam logic [6:0] J = 5; endpackage
module sub #(parameter Q = 3, parameter R = '1) (input [3:0] a, output [7:0] b); assign b = a + R + Q; endmodule
module untyped_override(input clk, input [4:0] a, input [3:0] c, output reg [7:0] r, output reg [7:0] s, output reg q, output [7:0] t, output [7:0] u);
 localparam P = '1, B = 4'd3, C = '0; localparam D = B ? '1 : '0; localparam signed E = 1; localparam [3:0] F = '1; localparam int G = '1; localparam H = ('1);
 sub #(.Q(4'd2), .R('0)) i1 (.a(c), .b(t)); sub #(.R(8'd3)) i2 (.a(c), .b(u));
 always @(posedge clk) begin r <= {P, a}; s <= {B, C} + F; q <= (a + pk::K + C) > 20; if (D == 5'h1f) r <= G + H + E + pk::J; end
endmodule
