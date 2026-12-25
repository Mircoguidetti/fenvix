module case_268200806_c0 #(parameter shortreal P0 = -3.5, parameter shortreal P1 = 1.0) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = 0; if (a > b) s = a - b; else if (a == 3) s = 9; f = s; end endfunction
  localparam [9:0] L0 = (((P0 > 1.5) % $rtoi(P1)) && -(6));
  localparam shortint L1 = 3;
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate if (L1 > 1'sh0) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= L1 ? d : 3; z <= d + L1; end
  assign y = {L1 ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268200806(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output reg [4:0] r0, output reg [7:0] r1, output reg [4:0] r2, output reg [7:0] r3);
  case_268200806_c0 #(0.7, 4) u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268200806_c0 u0_1(clk, a, d, y0_1, v0_1); defparam u0_1.P1 = 0.7;
  always @(posedge clk) begin
    r0 <= $signed({e[7:4], e[3:0]}) / $signed((e | 8'h0));
    r1 <= $signed(~(~d)) / $signed({e[7:4], e[3:0]});
    r2 <= (d << 0) / (e ^ 8'd0);
    r3 <= (8'hff & e) / (8'hff & e);
  end
endmodule
