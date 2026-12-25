module ii2(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] m [0:3]; wire [7:0] n = m[a[1:0]]; always @(posedge clk) begin y = n; m[a[1:0]] = a; z = y + 1; end endmodule
