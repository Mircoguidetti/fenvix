module h05 (input logic clk, input logic [1:0] op, input logic [7:0] a, output logic [7:0] y);
 typedef enum logic [1:0] {A, B, C, X='x} t;  parameter W = 8;
 if (W == 8) begin assign y = a; end else assign y = 0;
endmodule
