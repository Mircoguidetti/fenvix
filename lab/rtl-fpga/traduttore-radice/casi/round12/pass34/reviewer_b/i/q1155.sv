module t(input logic clk, input logic signed [2:0] s, input logic [1:0] d, output logic [11:0] y); logic [0:5][1:0] v = 0; always @(posedge clk) v[s ^ 3'sd1] <= d; assign y = v; endmodule
