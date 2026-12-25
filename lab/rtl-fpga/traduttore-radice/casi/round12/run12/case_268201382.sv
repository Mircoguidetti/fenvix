module case_268201382_c0 #(parameter shortint P0 = 16'shc0d, parameter shortint P1 = '0) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam integer L0 = P1;
  localparam shortint L1 = ((1 >= 7) / L0);
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate if (L1 == P1) assign g = d + 1; else assign g = ~d; endgenerate
  reg [((L1 ? L1 : 4)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= $signed(d) < P1; z <= f(d, L1); end
  assign y = {L1 ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268201382(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output reg [4:0] r0, output reg [7:0] r1, output reg [7:0] r2, output reg [7:0] r3);
  case_268201382_c0 #(.P1(2)) u0_0(clk, a, e, y0_0, v0_0);
  always @(posedge clk) begin
    r0 <= {a, (d + 8'd0) / (d + 8'd0)};
    r1 <= (d / ~(~d)) + e;
    r2 <= (d / 8'd1) / {d[7:4], d[3:0]};
    r3 <= $signed((e | 8'h0)) / $signed((e | 8'h0));
  end
endmodule
