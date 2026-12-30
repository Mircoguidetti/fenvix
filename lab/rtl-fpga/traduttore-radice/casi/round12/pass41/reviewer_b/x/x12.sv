module x12(input logic clk, input logic [7:0] a, b, output logic [7:0] y); wire [7:0] #0 w = a & b; assign (strong1, weak0) y = w;
endmodule
