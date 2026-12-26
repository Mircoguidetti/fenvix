module x2e (input [7:0] a, output [7:0] y); typedef struct packed {logic e; logic [2:0] n;} c_t; localparam c_t C = '{e: 1'bx, n: 3}; if (C.e) assign y = a; else assign y = ~a; endmodule
