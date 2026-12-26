module d6(input clk, input [3:0] a, output logic [7:0] y); struct packed {logic [3:0] h; logic [3:0] l;} r = 8'hA5; assign r.l = a; always_ff @(posedge clk) y <= y + r; endmodule
