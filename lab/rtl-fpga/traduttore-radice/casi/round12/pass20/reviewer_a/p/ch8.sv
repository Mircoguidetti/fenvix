
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = (a + b > 200); assign e = {24'b0,a} + {24'b0,b} > 32'd200;
endmodule
