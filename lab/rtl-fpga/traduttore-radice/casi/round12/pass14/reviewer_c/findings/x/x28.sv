module x28(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; task automatic t(input int k); m[k] <= b; endtask always_ff @(posedge clk) t(a); endmodule
