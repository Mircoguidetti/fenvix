module wb_two_regs(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0, z = 0; wire [7:0] w = x ^ z; always @(posedge clk) begin y <= w; x = x + s; z = z + 1; end endmodule
