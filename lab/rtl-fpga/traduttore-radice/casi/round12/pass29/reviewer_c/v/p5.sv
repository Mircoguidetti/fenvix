module p5(input [7:0] a, output [7:0] y); localparam logic X = 'x; if (X) assign y = a; else assign y = ~a; endmodule
