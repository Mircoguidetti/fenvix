module t(input clk, input [3:0] a, output logic [3:0] y, e);
always_comb begin y=0; unique casez (a) 4'b1???: y=1; 4'b?1??: y=2; 4'b??1?: y=3; default: y=4; endcase end
always_comb begin e=0; if (a[3]) e=1; else if (a[2]) e=2; else if (a[1]) e=3; else e=4; end
endmodule
