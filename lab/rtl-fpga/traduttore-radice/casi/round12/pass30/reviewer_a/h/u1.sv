typedef enum logic [2:0] {A, B, C, D, E} st_t;
module u1(input clk, input rst, input [3:0] x, output st_t s, output logic [7:0] n);
  st_t p; always_ff @(posedge clk or posedge rst) if (rst) begin s <= A; p <= E; n <= 0; end else begin s <= x[0] ? s.next() : s.prev(2); p <= s; if (s == s.last()) n <= n + s.num(); else if (p == s.first()) n <= n ^ x; end
endmodule
