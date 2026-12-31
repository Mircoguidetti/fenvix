module t(input clk, input [7:0] a, output logic [7:0] y);
 parameter string S = "a  b\n   c"; assign y = S == "a  b\n   c" ? a : ~a;
endmodule
