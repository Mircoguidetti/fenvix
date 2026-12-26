module t(input clk, input [7:0] d, output logic [31:0] o);
function automatic [511:0] pr(input int n); int c, x; logic ok; pr = 0; c = 0; x = 2; while (c < n) begin ok = 1; for (int j=2;j*j<=x;j++) if (x % j == 0) begin ok = 0; break; end if (ok) begin pr[c*16 +: 16] = x; c++; end x++; end endfunction
localparam [511:0] P = pr(32); always_ff @(posedge clk) o <= P[d[4:0]*16 +: 16]; endmodule