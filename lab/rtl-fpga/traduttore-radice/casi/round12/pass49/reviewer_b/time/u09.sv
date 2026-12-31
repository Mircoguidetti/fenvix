// PLRU over N sets, 8 ways, packed state array and function
module t(input clk, rst, input h, input [$clog2(@N)-1:0] s, input [2:0] w, output logic [2:0] v);
 localparam N = @N; logic [N-1:0][6:0] p; function automatic logic [6:0] up(input logic [6:0] o, input logic [2:0] w); int n; up = o; n = 0; for (int l = 2; l >= 0; l--) begin up[n] = ~w[l]; n = 2 * n + 1 + w[l]; end endfunction
 function automatic logic [2:0] vi(input logic [6:0] o); int n; n = 0; for (int l = 2; l >= 0; l--) begin vi[l] = o[n]; n = 2 * n + 1 + o[n]; end endfunction
 always_ff @(posedge clk) if (rst) p <= '0; else if (h) p[s] <= up(p[s], w); assign v = vi(p[s]); endmodule
