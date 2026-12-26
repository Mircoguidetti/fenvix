
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire signed [3:0] p=a[3:0]; assign g=(p==15); assign h=0;
endmodule
