// Parameters whose type counts when a bench reads them: packed dimensions, an ascending range, an unsigned type, a
// packed struct of a package, and two without a type (a bench that gives `K` a real value changes `K / 4`).
package pkp_pkg;
  typedef struct packed {logic [3:0] a; logic [3:0] b;} cfg_t;
endpackage
module pkp #(parameter logic [3:0][7:0] TAB = 32'h40302010, parameter logic [0:7] MSK = 8'h01,
             parameter int unsigned MAXV = 9, parameter pkp_pkg::cfg_t CFG = '{a: 4'd2, b: 4'd3},
             parameter K = 2, M = 4'd9)
  (input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 8'd0;
  always @(posedge clk) q <= d + TAB[d[1:0]] + MSK + 8'(K / 4) + {4'd0, CFG.a};
endmodule
