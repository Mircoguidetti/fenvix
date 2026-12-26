module sub #(parameter logic X = 1'b0)(input [7:0] a, output [7:0] y); if (X) assign y = a; else assign y = ~a; endmodule
module p4(input [7:0] a, output [7:0] y); sub #(.X(1'bx)) u(a, y); endmodule
