//TOP t
module t(input clk, input [4095:0] d, input [11:0] s, input [1:0] op, output logic [4095:0] q); logic [4095:0] x; always_comb case (op) 0: x = d << s; 1: x = d >> s; 2: x = (d >> s) | (d << (4096 - s)); default: x = $signed(d) >>> s; endcase always_ff @(posedge clk) q <= x; endmodule
