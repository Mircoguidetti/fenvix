
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] t; function automatic logic f(input [7:0] x); return x > 5; endfunction always_comb begin o = 0; if (a[0] && f(b)) o = 1; end assign e = a[0] && b > 5;
endmodule
