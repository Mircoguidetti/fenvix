module k07(input clk, we, input [3:0] wa, ra, input [31:0] d, output logic [31:0] q); // memory with an initial loop and byte lanes as packed array
logic [3:0][7:0] m [16]; initial for (int i = 0; i < 16; i++) m[i] = 32'(i * 257); always_ff @(posedge clk) begin if (we) m[wa][1] <= d[7:0]; q <= m[ra]; end endmodule
