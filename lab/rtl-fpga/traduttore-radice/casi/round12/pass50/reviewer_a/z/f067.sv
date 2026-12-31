module t(input clk, input [7:0] a, output logic [7:0] y);
 localparam K = $rtoi($ceil(10.2)) + $clog2(33); assign y = a + K;
endmodule
