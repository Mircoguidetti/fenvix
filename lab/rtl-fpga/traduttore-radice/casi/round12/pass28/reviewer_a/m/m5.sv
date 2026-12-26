//C clk=2
module m5(input clk, input [99:0] a, input [6:0] i, input [7:0] b, output logic [99:0] y, output [7:0] z);
 always_ff @(posedge clk) if (i < 100) y[i] <= b[0]; else y[i[2:0] * 13 +: 8] <= b; assign z = y[i +: 8] ^ b;
endmodule
