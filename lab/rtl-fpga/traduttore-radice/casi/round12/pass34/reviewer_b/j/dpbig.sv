module t(input logic clk, input logic wa, wb, input logic [15:0] a, b, r, input logic [15:0] da, db, output logic [15:0] q);
 logic [15:0] m [0:65535]; always_ff @(posedge clk) begin if (wa) m[a] <= da; if (wb) m[b] <= db; q <= m[r]; end
endmodule
