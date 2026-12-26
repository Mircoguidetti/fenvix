
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always @* (* parallel_case *) case (1'b1) a[0]: o = 1; a[1]: o = 2; default: o = 3; endcase assign e = a[0] ? 1 : a[1] ? 2 : 3;
endmodule
