module case_268200203_c0 #(parameter shortreal P0 = 0.7, P1 = 2'h1, parameter shortint P2 = -1) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam byte L0 = (P0 > 1.5);
  localparam byte L1 = ((L0 || 2) >= ((P0 > 1.5) & L0));
  localparam L2 = ((8 ? P1 : (P0 > 1.5)) > ((P0 > 1.5) >>> 4));
  localparam W = ((P0 > 1.5) & 7) + 1;
  wire [15:0] g;
  generate case ((P0 > 1.5)) 8: assign g = d + 2; 33'sh844b97de: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [(((P0 > 1.5) & P1)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d * L0; z <= {(P0 > 1.5), a}; end
  assign y = {(P0 > 1.5) ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268200203(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output reg [7:0] r0, output reg [12:0] r1, output reg [8:0] r2, output reg [8:0] r3);
  case_268200203_c0 #(.P2(3)) u0_0(clk, a, e, y0_0, v0_0);
  case_268200203_c0 u0_1(clk, a, d, y0_1, v0_1); defparam u0_1.P0 = 0.7; defparam u0_1.P1 = 1'sh0;
  case_268200203_c0 u0_2(clk, a, d, y0_2, v0_2);
  always @(posedge clk) begin
    r0 <= ({d[7:4], d[3:0]} / (d | 8'h0)) + e;
    r1 <= {a, {d[7:4], d[3:0]} / {e[7:4], e[3:0]}};
    r2 <= (d * 8'd1) / (e / 8'd1);
    r3 <= $signed((d | 8'h0)) / $signed(e);
  end
endmodule
