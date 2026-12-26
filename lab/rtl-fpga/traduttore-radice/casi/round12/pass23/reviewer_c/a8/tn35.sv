
module tn35(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [15:0] m[4]; always_ff @(posedge clk) m[a[1:0]]<=a[7:0]+b[7:0]; assign y=m[b[1:0]]; logic [15:0] n[4]; always_ff @(posedge clk) n[a[1:0]]<=16'(a[7:0])+16'(b[7:0]); assign e=n[b[1:0]]; endmodule 
