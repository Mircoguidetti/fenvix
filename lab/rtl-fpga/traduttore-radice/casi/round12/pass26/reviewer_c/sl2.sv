module sl2 #(parameter W = 40)(input clk, input [31:0] a, output logic [31:0] z); typedef struct packed {logic [7:0] t; logic [31:0] d;} beat; assign z = {<<beat{a}}; endmodule
