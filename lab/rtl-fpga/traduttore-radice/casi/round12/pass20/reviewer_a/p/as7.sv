
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin o = 0; priority casez (a) 8'b???????1: o = 1; 8'b??????1?: o = 2; endcase end assign e = a[0] ? 1 : a[1] ? 2 : 0;
endmodule
