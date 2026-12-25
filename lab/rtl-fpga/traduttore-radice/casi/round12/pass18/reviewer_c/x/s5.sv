module t(input clk, input [15:0] a, output logic [31:0] x); typedef struct packed {logic [7:0] h, l;} h_t; h_t h; assign h = h_t'({<<8{a}}); assign x = h_t'({<<8{a}}); endmodule
