
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0] x; always_comb begin x = a[3:0]; x += b[3:0]; x >>= 1; o = x; end wire [3:0] z = a[3:0] + b[3:0]; assign e = z >> 1;
endmodule
