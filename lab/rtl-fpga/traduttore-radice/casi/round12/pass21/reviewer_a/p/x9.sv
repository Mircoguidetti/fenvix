 module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=P; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 generate if (1) begin : A localparam logic [15:0] W=200; end if (1) begin : B localparam logic [7:0] W=200; m #(.P(W+W)) u(g); end if (1) begin : C localparam logic [15:0] W=200; end endgenerate assign h=400;
endmodule
