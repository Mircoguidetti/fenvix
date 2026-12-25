module l01(input clk, input signed [3:0] a, b, input [1:0] op, output logic signed [95:0] y, output logic signed [39:0] z, output logic [31:0] p, output logic [15:0] q, output logic [63:0] s);
 always_comb case (op) 0: y = $signed({a, 92'd0}) / 96'(b); 1: y = 96'(a) * 96'(b) + 5; 2: y = (a > b) ? 96'(a) - 96'(b) : 96'(b) - 96'(a); default: y = 96'(a ^ b) | 96'h100; endcase
 always_comb case (op) 0: z = $signed({a, 36'd0}) / 40'(b); 1: z = $signed({a, 36'd0}) % 40'(b); 2: z = (a > b) ? 40'(a) - 40'(b) : 40'(b) - 40'(a); default: z = 40'(a ^ b) | 40'h100; endcase
 always_comb case (op) 0: p = 32'(a) ** b; 1: p = 32'(4'(a)) ** b; 2: p = $signed(32'(a) + 1) ** $signed(b); default: p = 32'(a ^ b) | 32'(a) ** 4'(b); endcase
 always_comb case (op) 0: q = $signed({a, 12'd0}) / 16'(b); 1: q = $signed({a, 12'd0}) % 16'(b); 2: q = 16'($clog2({b, a})); default: q = 16'(a ^ b) | 16'(-a) / 16'(b); endcase
 always_comb case (op) 0: s = 64'(a) ** b; 1: s = $signed({a, 60'd0}) % 64'(b); 2: s = 64'(a) >>> 6'(b); default: s = $signed({a, 60'd0}) >>> {b, a[0]}; endcase
endmodule
