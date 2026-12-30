module e4(input logic [3:0] a, output logic [3:0] y); typedef enum logic [3:0] {A = 4'd3, X = 'x} t; if (X == 0) assign y = a; else assign y = ~a; endmodule
