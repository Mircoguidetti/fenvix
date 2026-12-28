module t(input clk, input [7:0] a, output logic [7:0] o, p); wire w = a[0] & ~a[0]; always @(posedge w) o = 8'd3; always @(negedge w) p = 8'd3; endmodule
