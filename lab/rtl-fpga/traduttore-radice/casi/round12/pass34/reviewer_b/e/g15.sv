module t(input logic clk, input logic [7:0] a, output logic [7:0] y); assign y = a[7] ? {4{a[1:0]}} : ~&a ? !a : -(a == 3); endmodule
