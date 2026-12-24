module c #(parameter T = 0)(input [3:0] a, output [3:0] y); generate case (T) 0: assign y = a; 1, 2: assign y = ~a; default: assign y = a + T; endcase endgenerate endmodule
module k15_generate_case(input clk, input [3:0] a, output reg [3:0] q); wire [3:0] x, y, z; c u(a, x); c #(2) v(a, y); c #(5) w(a, z); always @(posedge clk) q <= x ^ (y + z); endmodule
