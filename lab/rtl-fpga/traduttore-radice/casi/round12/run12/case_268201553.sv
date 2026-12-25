module case_268201553_c0 #(parameter signed [1:0] P0 = 4'hf, parameter real P1 = 16777217.0) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = a; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam L0 = (&(int'(P1)) ? '1 : (3 == P0));
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  generate if (L0 == int'(P1)) assign g = d + 1; else assign g = ~d; endgenerate
  reg [(4'(16'h9a14)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {L0, a}; z <= d[L0 & 7]; end
  assign y = {d > int'(P1)} + g;
  assign v = q + (z << 4);
endmodule
module case_268201553(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output reg [4:0] r0, output reg [4:0] r1, output reg [7:0] r2, output reg [4:0] r3);
  case_268201553_c0 #(.P0(8'h4)) u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268201553_c0 #(2, 4) u0_1(clk, a, d, y0_1, v0_1);
  always @(posedge clk) begin
    r0 <= $signed((e * 8'd1)) / $signed({e[7:4], e[3:0]});
    r1 <= {d[7:4], d[3:0]} / (e << 0);
    r2 <= (1'b1 ? d : 8'd3) / {d[7:4], d[3:0]};
    r3 <= ({d[7:4], d[3:0]} / (d << 0)) + e;
  end
endmodule
