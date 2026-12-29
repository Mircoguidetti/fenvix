module t(input clk, input [3:0] a, output logic [3:0] y); always @(posedge clk) begin y <= a; end property p; @(posedge clk) a |=> y; endproperty cover property (p); endmodule
