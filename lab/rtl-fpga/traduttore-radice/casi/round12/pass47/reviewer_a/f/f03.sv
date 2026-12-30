module t(input clk, input signed [7:0] a [4], b [4], input [1:0] mode, output logic signed [19:0] y, output logic signed [7:0] s);
// dot product with modes, rounding half to even, saturation
logic signed [19:0] acc; logic signed [15:0] p [4];
always_comb begin acc = '0; foreach (p[i]) begin case (mode) 2'd0: p[i] = a[i] * b[i]; 2'd1: p[i] = 16'(signed'(a[i][3:0])) * signed'(b[i][3:0]) + (signed'(a[i][7:4]) * signed'(b[i][7:4])); 2'd2: p[i] = $signed({1'b0, a[i]}) * b[i]; default: p[i] = {8'd0, a[i]} * {8'd0, b[i]}; endcase acc += p[i]; end end
function automatic logic signed [7:0] sat(input logic signed [19:0] x, input int sh); logic signed [19:0] r; logic rnd; rnd = x[sh-1] & ((|(x & ((20'd1 << (sh - 1)) - 1))) | x[sh]); r = (x >>> sh) + 20'(rnd); if (r > 127) return 127; else if (r < -128) return -128; return r[7:0]; endfunction
always_ff @(posedge clk) begin y <= acc; s <= sat(acc, 4 + mode); end
endmodule
