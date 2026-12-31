module t(input clk, input [7:0] a, output logic [7:0] y);
 assign y = (a ==? 8'b1??1_0??0) + (a !=? 8'b0xx0_xxxx) + (a === 8'h33);
endmodule
