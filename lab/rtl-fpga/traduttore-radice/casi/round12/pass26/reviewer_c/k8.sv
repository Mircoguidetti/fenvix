module k8(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
function automatic logic h(input logic x); return x & f; endfunction
always @(posedge clk iff h(en)) q <= q + a; always @(a[0] iff en) r <= r + a;
endmodule
