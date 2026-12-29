module t(input logic clk, input logic [7:0] a, output logic [7:0] y, z); logic [7:0] t; always @(posedge clk) begin t = a + 1; y <= t; if (a[0]) t = t >> 1; z <= t; end endmodule
