// ge2 gen case
module t(input [7:0] a, output [7:0] g, h); localparam P = 2; case (P) 0: assign g = 0; 1, 2: assign g = a; default: assign g = 1; endcase assign h = a; endmodule
