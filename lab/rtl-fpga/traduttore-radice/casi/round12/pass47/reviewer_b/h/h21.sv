module h21(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0] c; assign #0 c = a; always_ff @(posedge clk) y <= #0.5 c; endmodule
