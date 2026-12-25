module dw4(input clk, input [7:0] a, input [1:0] s, output [7:0] z, output logic [7:0] w);
 wire [7:0] arr[2]; assign arr[0] = a; assign arr[1] = a; assign z = arr[0] / arr[1];
 always_comb begin automatic logic [7:0] t = a; w = 0; for (int k = 0; k < 2; k++) w = w + (t / a); end
endmodule
