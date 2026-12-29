module spmem(input logic clk, input logic cs,we, input logic [9:0] a, input logic [127:0] d, input logic [127:0] bm, output logic [127:0] q);
 logic [127:0] m [1024]; always_ff @(posedge clk) if (cs) begin if (we) m[a] <= (m[a] & ~bm) | (d & bm); else q <= m[a]; end
endmodule
