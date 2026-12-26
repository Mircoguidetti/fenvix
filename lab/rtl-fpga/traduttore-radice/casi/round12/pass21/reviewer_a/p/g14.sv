
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire [3:0] p=a[3:0]; assign g=|(~p); assign h=p!=15;
endmodule
