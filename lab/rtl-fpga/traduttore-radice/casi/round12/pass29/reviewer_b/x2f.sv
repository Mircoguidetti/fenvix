module x2f (input [7:0] a, output [7:0] y); localparam logic P = 1'bx; case (P) 1'b1: assign y = a; default: assign y = ~a; endcase endmodule
