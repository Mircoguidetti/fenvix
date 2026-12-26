module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
longint l; always_comb begin l=longint'(sa)*w; y=l; end assign r={{56{sa[7]}},sa}*{32'd0,w};

endmodule
