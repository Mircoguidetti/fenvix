module d14_wire_arr_dyn(input clk, input [3:0] a, input [3:0] b, input [1:0] i, output reg [3:0] q); wire [3:0] w [0:3]; assign w[0] = a; assign w[1] = b; assign w[2] = a + b; assign w[3] = 4'd9; always @(posedge clk) q <= w[i];
endmodule
