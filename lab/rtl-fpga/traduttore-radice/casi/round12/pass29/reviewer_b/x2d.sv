module x2d (input [7:0] a, output [7:0] y); localparam logic P = 1'bx; if (P || 0) assign y = a; else assign y = ~a; endmodule
