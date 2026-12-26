module t(input clk, input [3:0] a, output logic [3:0] y, e);
always_comb begin y=9; priority case (a) 1: y=1; 2: y=2; endcase end
always_comb begin e=9; if (a==1) e=1; else if (a==2) e=2;  end
endmodule
