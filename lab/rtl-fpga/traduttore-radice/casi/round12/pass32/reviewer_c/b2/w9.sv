module t(input clk, input [7:0] a, output logic [7:0] o); struct packed {logic [3:0] x, y;} w; assign w = '0; always @(w.x) o = a; endmodule
