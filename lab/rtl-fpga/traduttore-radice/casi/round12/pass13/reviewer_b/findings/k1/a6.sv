module a6(input clk, input [3:0] a, output logic [3:0] s [0:2], output logic v); assign s[0] = 4'd2; always_ff @(posedge clk) v <= a[0]; assign s[1] = 4'd3; assign s[2] = '0; endmodule
