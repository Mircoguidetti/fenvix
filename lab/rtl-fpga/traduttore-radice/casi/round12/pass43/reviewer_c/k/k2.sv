module k2 (input logic clk, input logic [7:0] a, b, output logic [7:0] x, y, output logic [15:0] z);
 always_ff @(posedge clk) begin static int n = 3; n = n + a; x <= n[7:0]; end
 function int cnt(input logic [7:0] v); int c; c = 0; for (int i = 0; i < 8; i++) c += v[i]; return c; endfunction
 always_ff @(posedge clk) y <= cnt(a) + cnt(b);
 always_comb begin z = {<<4{a[6:0], b}}; end
endmodule
