// Round 31: the chip sees the names of a package with `import` (in the header here, in the body of the sub-module), and
// a bench bind uses them in its connections. The sub-module takes LIMIT from another package than the top module.
package bpn_pkg;
  typedef enum logic [1:0] {IDLE = 2'd1, RUN = 2'd2, DONE = 2'd3} state_t;
  localparam logic [7:0] LIMIT = 8'd3;
endpackage
package bpn_pkg2;
  localparam logic [7:0] LIMIT = 8'd77;
endpackage
module bpn_leaf(input logic clk, input logic a, output logic y);
  import bpn_pkg::RUN;
  import bpn_pkg2::*;
  always @(posedge clk) y <= a;
endmodule
module bpn import bpn_pkg::*; (input logic clk, input logic go, output state_t st, output logic [7:0] cnt);
  logic y;
  bpn_leaf u_leaf(.clk(clk), .a(go), .y(y));
  if (1) begin : g
    import bpn_pkg2::*;   // not in the scope of the module: a bind that names LIMIT gets 3
    logic [7:0] t;
    always @(posedge clk) t <= LIMIT;
  end
  initial begin st = IDLE; cnt = 8'd0; end
  always @(posedge clk)
    case (st)
      IDLE: if (go) st <= RUN;
      RUN: begin cnt <= cnt + 8'd1; if (cnt == LIMIT) st <= DONE; end
      default: begin st <= IDLE; cnt <= 8'd0; end
    endcase
endmodule
