module t(input clk, input [3:0] n, input [7:0] a, b, output logic [7:0] y, z, output logic [3:0] k0);
// counters inside of an index, in conditions and in function calls
function automatic logic [7:0] pk(input logic [7:0] x); int k = 0; pk = 0; for (int i = 0; i < 8; i++) if (x[i]) pk[k++] = 1; endfunction
function automatic logic [7:0] rv(input logic [7:0] x); int k = 7; for (int i = 0; i < 8; i++) rv[k--] = x[i]; endfunction
function automatic logic [7:0] pr(input logic [7:0] x); int k = -1; pr = 0; for (int i = 0; i < 8; i++) begin if (x[i]) pr[++k] = x[i] ^ x[7 - i]; end endfunction
function automatic logic [7:0] ov(input logic [7:0] x, y); int k = 0; ov = 0; for (int i = 0; i < 8; i++) if (x[i]) ov[k++] = y[i]; for (int i = 0; i < 8; i++) if (!x[i]) ov[k++] = ~y[i]; endfunction
always_ff @(posedge clk) begin y <= pk(a) ^ rv(b); z <= pr(a) + ov(a, b); end assign k0 = $countones(a);
endmodule
