typedef struct packed {int w; logic [7:0] m; logic e;} cfg; module c #(parameter cfg C='{w:4,m:8'hf0,e:1})(input [7:0] a, output [31:0] o); wire [C.w-1:0] q=a&C.m; if (C.e) assign o=q; else assign o=~q; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] o1,o2; c c1(a,o1); c #('{8,8'h3c,0}) c2(a,o2); assign y={o1,o2}; assign r={28'd0,4'd0,24'hffffff,~(a&8'h3c)};

endmodule
