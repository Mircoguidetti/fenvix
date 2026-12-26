//C clk=2 rst_n
module st(input clk, rst_n, input [15:0] d, input v, input [1:0] i, output logic [15:0] o, output logic [3:0] vv, output logic any);
  typedef struct packed {logic [3:0] tag; logic [7:0] dat; logic dirty, val; logic [1:0] st;} line_t; line_t [3:0] c; line_t n;
  always_comb begin n = c[i]; n.val = 1'b1; if (v) begin n.dat = d[7:0]; n.dirty = |d[15:8]; n.st++; end else n = '{val: 1'b0, default: '1}; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= '{default: '{tag: 4'd9, default: '0}}; else begin c[i] <= n; c[i ^ 2'd1].tag <= d[3:0]; end
  assign o = c[i]; always_comb foreach (vv[k]) vv[k] = c[k].val & c[k].dirty; assign any = vv inside {4'b1???, 4'd1, [4'd3:4'd5]};
endmodule
