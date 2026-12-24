module t(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] x);
 function automatic logic par(input int lo, input int n); if (n == 1) par = x[lo]; else par = par(lo, n/2) ^ par(lo + n/2, n/2); endfunction
 always_ff @(posedge clk) begin x <= x + a; y <= {y[6:0], par(0, 8)}; end
endmodule
