module case_268301915_u0_c1 #(parameter [2:0] P = 13, parameter W = 3) (input clk, input [W-1:0] x, input signed [11:0] y, output reg signed [19:0] o);
  always @(posedge clk) o <= x + P;
endmodule
module case_268301915_u0(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg signed [7:0] q0, output reg [0:0] q1, output reg [32:0] q2, output reg signed [2:0] q3);
  always @(posedge clk) priority casez (b[2:0]) 3'b000: q0 <= ((d - f) << 4); 3'd7: q0 <= (^(b) == 4'd13); default: ; endcase
  wire [39:0] w1; case_268301915_u0_c1 #(.P('d30)) u1 (.clk(clk), .x(((f & g) >= b[3:3])), .y(((b ? d : c) ^ (f[11:3] == e))), .o(w1));
  always @(posedge clk) q1 <= w1;
  wire signed [0:0] h2; wire [2:0] l2; assign {h2, l2} = b;
  always @(posedge clk) q2 <= h2 ^ l2;
  reg signed [8:0] t3; always @* begin t3 = (-(a) >>> 5); priority casez ({a, b[1:0]}) 4'b1110: t3 = g; 4'b10?0: t3 = (g[30:25] ? a : (d >> 5)); 4'b01??: t3 = ((c | e) * &(c)); 4'b1?10: t3 = |((5'sd10 ? g : c)); default: ; endcase end
  always @(posedge clk) q3 <= t3;
endmodule

module case_268301915_u1_c0 #(parameter signed P0 = 2, parameter shortint P1 = 0) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = a; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam L0 = $clog2($bits(P1));
  localparam L1 = P1;
  localparam W = (P1 & 7) + 1;
  wire [15:0] g;
  generate case ($clog2(P1)) 6: assign g = d + 2; 1'h1: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [((L1 | 2)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {P1, a}; z <= d[P1 & 7]; end
  assign y = {d > L1} + g;
  assign v = q + (z << 4);
endmodule
module case_268301915_u1_c1 #(parameter integer P0 = 5'bx1, parameter signed [1:0] P1 = -1, P2 = 4'she) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam shortreal L0 = (f(P1, P1) > (P0 % P2));
  localparam L1 = 8;
  localparam L2 = (0 >>> 0);
  localparam W = ((L0 > 1.5) & 7) + 1;
  wire [15:0] g;
  generate case (4'(16'sh6f8c)) 16'sh38e2: assign g = d + 2; 2'h3: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {2{(L0 > 1.5)}} ^ d; z <= d + (L0 > 1.5); end
  assign y = {$signed(d) < P1} + g;
  assign v = q + (z << 4);
endmodule
module case_268301915_u1(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y1_0, output [40:0] v1_0, output reg [12:0] r0, output reg [7:0] r1, output reg [7:0] r2, output reg [4:0] r3);
  case_268301915_u1_c0 #(5'sh16) u0_0(clk, a, d, y0_0, v0_0);
  case_268301915_u1_c0 #(3'h5, 8'shb1) u0_1(clk, a, e, y0_1, v0_1);
  case_268301915_u1_c1 u1_0(clk, a, d, y1_0, v1_0);
  always @(posedge clk) begin
    r0 <= (~(~d) / {e[7:4], e[3:0]}) + e;
    r1 <= ((e * 8'd1) / (e | 8'h0)) + e;
    r2 <= (1'b1 ? d : 8'd3) / {d[7:4], d[3:0]};
    r3 <= {a, {d[7:4], d[3:0]} / (e | 8'h0)};
  end
endmodule

module case_268301915(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [348:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [7:0] w0_q0;
  wire [0:0] w0_q1;
  wire [32:0] w0_q2;
  wire [2:0] w0_q3;
  case_268301915_u0 u0(.clk(gate2), .rst(~late[1]), .rst_n(bus0[17]), .a(bus0[19:19]), .b(bus0[4:1]), .c(bus0[5:2]), .d(bus0[20:13]), .e(bus0[10:3] ^ {d, e}), .f(bus0[12:0]), .g(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3));
  wire some0 = w0_q0[0];
  wire [68:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, bus0};
  wire [40:0] w1_y0_0;
  wire [40:0] w1_v0_0;
  wire [40:0] w1_y0_1;
  wire [40:0] w1_v0_1;
  wire [40:0] w1_y1_0;
  wire [40:0] w1_v1_0;
  wire [12:0] w1_r0;
  wire [7:0] w1_r1;
  wire [7:0] w1_r2;
  wire [4:0] w1_r3;
  case_268301915_u1 u1(.clk(clk), .a(bus1[61:61]), .d(bus1[44:37] ^ {d, e}), .e(bus1[36:29]), .y0_0(w1_y0_0), .v0_0(w1_v0_0), .y0_1(w1_y0_1), .v0_1(w1_v0_1), .y1_0(w1_y1_0), .v1_0(w1_v1_0), .r0(w1_r0), .r1(w1_r1), .r2(w1_r2), .r3(w1_r3));
  assign o = {w1_y0_0, w1_v0_0, w1_y0_1, w1_v0_1, w1_y1_0, w1_v1_0, w1_r0, w1_r1, w1_r2, w1_r3, bus1};
endmodule
