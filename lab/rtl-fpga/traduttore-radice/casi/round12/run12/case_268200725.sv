module case_268200725_c0 #(parameter integer P0 = 3'h5, P1 = 8, parameter int P2 = 4) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin  case (a & 3) 0: s = b; 1: s = s + 1; default: s = 5; endcase f = s; end endfunction
  localparam integer L0 = (P0 ** 1);
  localparam real L1 = (f(L0, L0) == $clog2(P1));
  localparam bit [5:0] L2 = ((L0 ? (L1 > 1.5) : (L1 > 1.5)) && (8'h74 * L0));
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  generate case (L0) 4: assign g = d + 2; 2: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [(8) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= $signed(d) < P2; z <= f(d, L0); end
  assign y = {d > P2} + g;
  assign v = q + (z << 4);
endmodule
module case_268200725(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output reg [8:0] r0, output reg [7:0] r1, output reg [8:0] r2, output reg [4:0] r3);
  case_268200725_c0 u0_0(clk, a, e, y0_0, v0_0); defparam u0_0.P0 = 1'h1; defparam u0_0.P1 = 16'h9559; defparam u0_0.P2 = 1'h0;
  case_268200725_c0 #(.P0(1'sh0)) u0_1(clk, a, d, y0_1, v0_1);
  always @(posedge clk) begin
    r0 <= (d ^ 8'd0) / e;
    r1 <= ((d ^ 8'd0) / (d / 8'd1)) + e;
    r2 <= (d * 8'd1) / (e ^ 8'd0);
    r3 <= (e[7:0] / {e[7:4], e[3:0]}) + e;
  end
endmodule
