module t(input logic clk, input logic en, e2, input logic [3:0] s, input logic [7:0] a, b, c, output logic [7:0] y, z);
// a task that looks again at what its caller has looked at already
logic [7:0] r; function automatic logic [7:0] add(input logic v, input logic [7:0] x, k); add = x; if (!v) return add; add = add + k; endfunction always_comb begin r = a; if (en) r = add(en, r, b); y = r + 1; z = r; end
endmodule
