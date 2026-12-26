
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; always_comb begin x = s; x >>>= b[1:0]; x <<<= 1; o = x; end wire signed [7:0] z = s >>> b[1:0]; assign e = {{24{z[6]}}, z[6:0], 1'b0};
endmodule
