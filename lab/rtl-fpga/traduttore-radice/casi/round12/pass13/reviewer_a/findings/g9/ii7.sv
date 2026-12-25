module ii7(input clk, input [7:0] a, output logic [7:0] y, z); logic [7:0] x, l; always_latch if (!clk) l = x; always @(posedge clk) begin y = l; x = x + a; end assign z = x; endmodule
