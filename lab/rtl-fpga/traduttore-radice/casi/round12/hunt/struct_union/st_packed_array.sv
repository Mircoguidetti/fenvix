module st_packed_array(input clk, input [1:0] w, r, input [7:0] d, output logic [7:0] o, output logic [35:0] all);
  typedef struct packed { logic f; logic [1:0][3:0] n; } e_t;
  e_t [0:3] q;
  always_ff @(posedge clk) begin q[w].n[d[0]] <= d[7:4]; q[r].f <= ^d; end
  assign o = {q[r].n[0], q[w].n[1]}; assign all = q;
endmodule
