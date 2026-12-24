module caso_602265_c0 #(parameter logic signed [7:0] P0 = 2) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = a; case (a & 3) 0: s = b; 1: s = s + 1; default: s = 5; endcase f = s; end endfunction
  localparam L0 = ((P0 != 6'bx1) & (0 % P0));
  localparam [9:0] L1 = ((L0 - L0) < (4 + 8));
  localparam real L2 = (L1 ? (3'h2 == L0) : (4'ha + 4'h4));
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  generate case (L1) 8: assign g = d + 2; 4: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= L1; z <= d + L0; end
  assign y = {d > P0} + g;
  assign v = q + (z << 4);
endmodule
module caso_602265_c1 #(parameter signed [1:0] P0 = 6, parameter integer P1 = 1'sb1, parameter signed [7:0] P2 = 5) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 3; for (i = 0; i < (b & 7); i = i + 1) s = s + (a >> i); f = s; end endfunction
  localparam shortreal L0 = ((3 + P0) ? P0 : (P1 >= P0));
  localparam L1 = ((16'had48 >= 1) != (int'(L0 * 3) & P2));
  localparam shortreal L2 = 2'sh2;
  localparam W = (P0 & 7) + 1;
  wire [15:0] g;
  generate case (P0) 3'bx1: assign g = d + 2; 1'b1: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [(int'(L0 * 3)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d > P0; z <= d * P0; end
  assign y = {P0 ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module caso_602265(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output [40:0] y1_2, output [40:0] v1_2, output reg [12:0] r0, output reg [8:0] r1, output reg [4:0] r2, output reg [7:0] r3);
  caso_602265_c0 #(8'hb0) u0_0(clk, a, d, y0_0, v0_0);
  caso_602265_c0 u0_1(clk, a, e, y0_1, v0_1);
  caso_602265_c0 u0_2(clk, a, d ^ e, y0_2, v0_2);
  caso_602265_c1 u1_0(clk, a, e, y1_0, v1_0); defparam u1_0.P0 = 8'shff;
  caso_602265_c1 #(4'h4, 8'shff, 8'shff) u1_1(clk, a, d ^ e, y1_1, v1_1);
  caso_602265_c1 #(.P0(2'sh1), .P1('1), .P2(1'sb1)) u1_2(clk, a, d ^ e, y1_2, v1_2);
  always @(posedge clk) begin
    r0 <= (d << 0) / e;
    r1 <= (e == 8'd0 ? 8'd0 : e) / (e | 8'h0);
    r2 <= {a, ~(~e) / (e | 8'h0)};
    r3 <= $signed((e / 8'd1)) / $signed((e == 8'd0 ? 8'd0 : e));
  end
endmodule
