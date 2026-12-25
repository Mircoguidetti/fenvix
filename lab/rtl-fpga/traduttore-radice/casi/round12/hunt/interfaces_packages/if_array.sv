interface sif; logic [3:0] a; logic [3:0] b; modport i(input a, output b); endinterface
module leaf(sif.i s, input clk); always_ff @(posedge clk) s.b <= s.a + s.b; endmodule
module if_array(input clk, input [2:0][3:0] a, output [2:0][3:0] b); sif s [2:0](); genvar i; generate for (i = 0; i < 3; i++) begin : g assign s[i].a = a[i]; leaf l(s[i], clk); assign b[i] = s[i].b; end endgenerate endmodule
