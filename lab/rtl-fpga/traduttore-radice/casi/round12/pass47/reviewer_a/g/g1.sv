module t(input clk, input [2:0] h, input [95:0] d, input we, output logic [95:0] q);
localparam logic [1:0] TBL [8] = '{3, 1, 0, 2, 2, 0, 1, 3}; logic [95:0] m [4];
function automatic logic [1:0] rec(input logic [2:0] x, input int n); if (n == 0) return x[1:0]; return rec({x[1:0], x[2]}, n - 1) + 2'd1; endfunction
always_ff @(posedge clk) begin if (we) m[TBL[h]] = d; else m[rec(h, 2)] = d ^ 96'h1; q <= m[h[1:0]]; end
endmodule
