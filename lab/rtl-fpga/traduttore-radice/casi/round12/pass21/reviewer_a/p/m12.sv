 module m #(parameter type T=logic [3:0])(input T x, output [31:0] g); assign g=$bits(T)*256+x; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 m #(logic signed [11:0]) u(a,g); assign h=12*256+a;
endmodule
