module t(input clk, input [3:0] d, output logic [3:0] y, z); reg [3:0] tmp; always @(posedge clk) begin tmp = d + 1; y <= tmp; end always @(posedge clk) begin tmp = d ^ 3; z <= tmp; end endmodule
