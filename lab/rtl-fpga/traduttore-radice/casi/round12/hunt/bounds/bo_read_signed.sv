module bo_read_signed(input clk, input signed [3:0] i, input [15:0] a, output [7:0] o); assign o = a[i +: 8]; endmodule
