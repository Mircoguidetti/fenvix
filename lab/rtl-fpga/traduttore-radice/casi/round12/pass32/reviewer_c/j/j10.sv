module t(input clk, input [31:0] a, input [7:0] k, output logic hit); wire [39:0] p = a * k; always_ff @(posedge clk) hit <= p == 40'd300000; endmodule
