module q1(input clk, input [7:0] a, input e, output logic [7:0] y, output logic [15:0] z);
  // clocked processes: parts with = of a struct in an array of structs, by two processes
  typedef struct packed { logic [3:0] h; logic [3:0] l; } s; s m[2];
  always @(posedge clk) begin m[0].h = a[3:0]; if (e) m[1].h = m[0].l; end
  always @(posedge clk) begin m[0].l = a[7:4]; m[1].l = m[1].h ^ a[3:0]; end
  assign z = {m[0], m[1]};
  always @(posedge clk) y <= m[a[0]];
endmodule
