//# prot
module t(input clk, input [7:0] a, output [7:0] o); 
`pragma protect begin
assign o = a ^ `__LINE__;
`pragma protect end
endmodule
