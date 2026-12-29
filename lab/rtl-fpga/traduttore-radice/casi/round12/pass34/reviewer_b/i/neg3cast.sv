module t(input logic clk, input logic [1:0] z, input logic [1:0] d, output logic [19:0] y, output logic [2:0] j);
 logic [7:-2][1:0] v = 0; assign j = 3'(z + 4'd5); always @(posedge clk) v[3'(z + 4'd5)] <= d; assign y = v;
endmodule
