  module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=32'(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  m #(.P((8'd200 > 8'd100) + (8'd1 > 8'd0))) u(g); assign h=2;
endmodule
