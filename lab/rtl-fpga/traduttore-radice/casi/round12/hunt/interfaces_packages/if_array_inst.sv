interface sif2; logic [3:0] a; logic [3:0] b; endinterface
module leaf2(sif2 s, input clk, input [3:0] k); always_ff @(posedge clk) s.b <= s.a ^ k; endmodule
module if_array_inst(input clk, input [7:0] a, k, output [7:0] b); sif2 s [0:1](); assign s[0].a = a[3:0]; assign s[1].a = a[7:4]; leaf2 l [0:1](.s(s), .clk(clk), .k(k)); assign b = {s[1].b, s[0].b}; endmodule
