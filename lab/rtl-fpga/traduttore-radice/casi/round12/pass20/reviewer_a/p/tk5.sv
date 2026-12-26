
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tt(input signed [3:0] x, output signed [3:0] y); y = x; endtask logic signed [7:0] m; always_comb begin tt(a, m); o = m; end assign e = {{28{a[3]}}, a[3:0]};
endmodule
