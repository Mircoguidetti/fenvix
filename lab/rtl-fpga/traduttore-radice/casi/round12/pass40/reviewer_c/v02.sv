module v02 (input logic clk, input logic a, output logic b); typedef enum logic [1:0] {A, B, X = 2'bxx} t; assign b = a; endmodule
