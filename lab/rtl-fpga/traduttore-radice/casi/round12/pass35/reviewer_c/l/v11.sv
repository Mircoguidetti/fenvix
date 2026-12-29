module t(input clk, input [7:0] a, output logic [15:0] y); logic signed [7:0] x; logic [3:0] u; always_comb begin x = a; u = a[3:0]; end always @(posedge clk) y <= x * u + (x + u); endmodule
