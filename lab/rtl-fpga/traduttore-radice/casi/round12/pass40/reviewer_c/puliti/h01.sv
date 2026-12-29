module h01 (input logic clk, input logic [1:0] op, input logic [7:0] a, output logic [7:0] y);
 typedef enum logic [1:0] {A, B, C, X='x} t;
 t d; assign d = t'(op);
 always_ff @(posedge clk) y <= d == B ? a : 0;
endmodule
