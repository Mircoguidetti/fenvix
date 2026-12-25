module wb_memory_no_wire(input clk, input we, input [2:0] ra, wa, input [7:0] d, output logic [7:0] q); logic [7:0] m[8]; always @(posedge clk) begin q <= m[ra]; if (we) m[wa] = d; end endmodule
