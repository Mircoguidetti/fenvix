module m_block_wfirst(input clk, input we, input [3:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:15]; always @(posedge clk) begin if (we) m[a] = d; q = m[a]; end endmodule
