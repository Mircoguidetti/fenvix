module r14(input logic clk, input logic t, input logic [7:0] a, output wire [7:0] y); bufif1 b [7:0] (y, a, t); bufif0 c [7:0] (y, ~a, t);
endmodule
