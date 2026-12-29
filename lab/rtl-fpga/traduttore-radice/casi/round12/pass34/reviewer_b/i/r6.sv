module t(input logic clk, input logic [3:0] a, input logic [1:0] d, output logic [11:0] y); logic [5:0][1:0] v = 0; always @(posedge clk) v[$signed(a[2:0]) ^ 3'sd1] <= d; assign y = v; endmodule
