module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] x; always_comb x = a; final $display("%0d", x); assign y = x;
endmodule
