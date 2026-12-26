 package q; localparam logic [1:0][7:0] A={8'd200,8'd200}; endpackage module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=32'(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  m #(.P(q::A[1]+q::A[0])) u(g); assign h=400;
endmodule
