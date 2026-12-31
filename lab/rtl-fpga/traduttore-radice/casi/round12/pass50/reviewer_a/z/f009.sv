module t(input clk, input [15:0] a, output logic [7:0] y);
 logic [7:0] b[2]; always_comb begin {>>{b}} = a; y = b[1]; end
endmodule
