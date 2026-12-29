module t(input logic clk, input logic [2:0] a, input logic [7:0] d, output logic y, y2); logic [3:-4] v; assign v = d; assign y = v[$signed(2'(a))]; assign y2 = v[$signed(a[1:0])]; endmodule
