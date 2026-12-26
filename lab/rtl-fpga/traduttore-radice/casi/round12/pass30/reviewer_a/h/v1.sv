module v1(input clk, input rst_n, input push, input pop, input [7:0] d, output [7:0] q, output full, output empty);
  logic [7:0] m [5]; logic [2:0] w, r, c; function automatic logic [2:0] nx(input logic [2:0] p); return p == 3'd4 ? 3'd0 : p + 3'd1; endfunction
  assign full = c == 5, empty = c == 0, q = m[r];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {w, r, c} <= '0; else begin if (push && !full) begin m[w] <= d; w <= nx(w); end if (pop && !empty) r <= nx(r); c <= c + 3'(push && !full) - 3'(pop && !empty); end
endmodule
