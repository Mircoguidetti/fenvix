module t(input logic clk, input logic wa, wb, input logic [9:0] a, b, r, input logic [7:0] o, input logic [15:0] da, db, output logic [15:0] q);
 logic [15:0] m [0:1023]; always_ff @(posedge clk) begin if (wa) m[a + o] <= da; if (wb) m[b ^ {r[4:0],r[9:5]}] <= db; q <= m[r]; end
endmodule
