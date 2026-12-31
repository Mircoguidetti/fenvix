module t(input clk, input [7:0] a, output logic [47:0] y);
 localparam [47:0] S = "a\n   b"; assign y = S ^ a;
endmodule
