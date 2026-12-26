module u9(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
  typedef union packed {logic [7:0] b; struct packed {logic [3:0] h, l;} n;} U; U u [4]; logic [1:0] p;
  always_ff @(posedge clk) begin p <= p + 1; u[p].b <= a; u[p + 2'd1].n.h <= a[3:0]; {y, z} <= {u[a[1:0]].n, u[3 - p].n.l, u[p].n.h}; end
endmodule
