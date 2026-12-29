module t(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] #1 w = a; always_ff @(posedge clk) y <= #1 w; endmodule
