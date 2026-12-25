module t(input clk, input [7:0] a, input [7:0] b, input e, output logic [7:0] y, output logic [7:0] q, output logic [7:0] r);
 // specparam used, function in iff, assertion on, elsewhere-form
 specparam S = 3; wire [7:0] sp = a + S; logic [7:0] t1; function automatic logic ok(input [7:0] x); return ^x | x[3]; endfunction
 always @* begin if (e) t1 = a; else begin y = t1; t1 = b; end y = t1 ^ sp; end always_ff @(posedge clk iff ok(b)) q <= q + y; always_ff @(posedge clk) if (ok(q)) r <= r + 1; else r <= t1; endmodule
