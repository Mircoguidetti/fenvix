`define BODY function logic signed [3:0] f(input [3:0] x, output logic signed [3:0] y); y = x; return 0; endfunction logic signed [7:0] m; logic signed [3:0] k; always_comb begin k = f(a, m); o = m; end assign e = {{28{a[3]}}, a[3:0]};
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
