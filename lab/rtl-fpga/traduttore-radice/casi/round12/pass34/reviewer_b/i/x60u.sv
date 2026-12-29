module t(input logic clk, input logic [1:0] z, input logic [1:0] d, output logic [9:0] y); logic [0:9] v = 0; always @(posedge clk) v[$signed($unsigned(z)) +: 2] <= d; assign y = v; endmodule
