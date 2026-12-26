
module tr7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb case(8'({<<{a[7:0]}})) 8'h80,8'h0,8'h1,8'hff: y=1; default y=0; endcase assign e=a[7:0]==1||a[7:0]==0||a[7:0]==128||a[7:0]==255; endmodule 
