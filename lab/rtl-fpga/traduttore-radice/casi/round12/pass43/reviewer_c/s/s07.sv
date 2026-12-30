module s07(input clk, input rst_n, input [7:0] d, output logic [7:0] q); // reset with loop on memory
 logic [7:0] m[256]; logic [7:0] p; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin p <= 0; for (int i=0;i<256;i++) m[i] <= '0; end else begin p <= p+1; m[p] <= d; q <= m[d]; end endmodule
