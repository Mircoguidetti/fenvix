module m15(input clk, we, input [5:0] a, input [15:0] d, output logic [15:0] q); // write first with =
logic [15:0] m [64]; always @(posedge clk) begin if (we) m[a] = d; q = m[a]; end endmodule
