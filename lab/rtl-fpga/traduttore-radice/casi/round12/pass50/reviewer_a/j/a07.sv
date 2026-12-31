module t(input clk, input [15:0] a, b, input [1:0] op, output logic signed [31:0] y, output logic [15:0] z);
 wire signed [15:0] sa=a, sb=b; always_comb case (op) 0: y = sa*sb; 1: y = $signed({1'b0,a})*sb; 2: y = (sa*sb + 32'sd16384) >>> 15; default: y = sa / (sb|1); endcase
 assign z = (sa >>> b[3:0]) + (sa < sb ? -16'sd1 : sa % (sb|1));
endmodule
