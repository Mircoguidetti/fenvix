module fa1(input clk, input [0:7] a, input [-2:5] b, input signed [3:0] i, output [0:7] y, output [-2:5] z, output logic [0:3][0:7] m, output [3:0] w);
 assign y = {a[0:3], b[2:5]}; assign z = b << 1 | a[7]; always_ff @(posedge clk) begin m[a[0:1]] <= a; m[b[4:5]][i[1:0] +: 2] <= b[-2:-1]; end assign w = b[i[1:0] -: 2] + a[i[1:0]+4 -: 4];
endmodule
