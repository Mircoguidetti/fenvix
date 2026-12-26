
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; always_comb begin x = s; x >>>= 2; o = x; end assign e = {{26{s[7]}}, s[7:2]};
endmodule
