module st_array(input clk, input [1:0] w, r, input v, input [11:0] d, output logic [12:0] o, output any);
  typedef struct packed { logic valid; logic [7:0] data; logic [3:0] tag; } e_t;
  e_t q [0:3];
  always_ff @(posedge clk) begin q[w].valid <= v; if (v) {q[w].data, q[w].tag} <= d; if (r != w) q[r].valid <= 1'b0; end
  assign o = q[r]; assign any = q[0].valid | q[1].valid | q[2].valid | q[3].valid;
endmodule
