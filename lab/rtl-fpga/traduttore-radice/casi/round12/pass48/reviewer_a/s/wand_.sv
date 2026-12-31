
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
wire [3:0] w; pullup p[3:0](w); assign w = en ? a[3:0] : 4'bz; assign y = w;
endmodule
