
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function int cnt(input int k); static int n = 0; n = n + k; return n; endfunction logic [31:0] x, y; always_ff @(posedge clk) begin x <= cnt(a[1:0]); y <= cnt(1); end assign o = y; int z = 0; logic [31:0] v; always_ff @(posedge clk) begin z <= z + a[1:0] + 1; v <= z + a[1:0] + 1; end assign e = v;
endmodule
