module case_268200824_c0 #(parameter P0 = 1'h0, parameter logic signed [2:0] P1 = 3'h6, P2 = 6) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam shortreal L0 = $bits(P1);
  localparam signed L1 = 2;
  localparam W = (P1 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= P2; z <= d[P1 & 7]; end
  assign y = {d > P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268200824(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output reg [7:0] r0, output reg [4:0] r1, output reg [12:0] r2, output reg [7:0] r3);
  case_268200824_c0 #(.P2(5'bx0)) u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268200824_c0 #(.P0(7), .P2('1)) u0_1(clk, a, d ^ e, y0_1, v0_1);
  always @(posedge clk) begin
    r0 <= {a, (e << 0) / (e / 8'd1)};
    r1 <= (e | 8'h0) / {e[7:4], e[3:0]};
    r2 <= ((d << 0) / (8'hff & e)) + e;
    r3 <= (d * 8'd1) / (8'hff & e);
  end
endmodule
