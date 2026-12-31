module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 always_comb casez ({en,we,a}) 6'b1?_0???: q = d; 6'b01_????: q = e; 6'b00_1zzz: q = 8'h1; default: q = 0; endcase always_comb priority casez (d) 8'b???????1: r=0; 8'b??????10: r=1; 8'b?????100: r=2; default: r=9; endcase
endmodule
