module t_cx4(input [1:0] s, input [3:0] a, output logic [3:0] y); always_comb case (s) 2'bzz: y = a; 2'b01: y = 4'd7; default: y = 4'd9; endcase endmodule //S s=0,a=5;s=1;s=2;s=3 //O y //W 9 7 9 9
