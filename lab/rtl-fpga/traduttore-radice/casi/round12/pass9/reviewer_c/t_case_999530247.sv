// piece gy2
module case_999530247_u0(input clk, input clk2, input rst, input [7:0] a, input [7:0] b, input [2:0] i, input e, output [7:0] o0, output [7:0] o1, output [7:0] o2, output logic [7:0] o3, output [7:0] o4);
logic [7:0] v, w, x; logic [7:0] m[4]; logic d, g, l; logic [7:0] y; wire gk;
always @(posedge clk) d <= ~d; assign gk = d;
always @(posedge clk2) begin for (int n = 0, q = i; n < 3; n++) begin if (n == 0 || (i == 3)) v[1:0] <= {4'd0,v[7:4]}; q = q + 1; end for (int n = 0, q = i; n < 3; n++) begin if (n == 0 || i[0]) v[1:0] <= (e ? ({4'd0,v[7:4]} + y) : (e ? x : x)); q = q + 1; end  end
always @(posedge gk) begin for (int n = 0, q = i; n < 3; n++) begin if (n == 0 || b[7]) v[4:2] <= (a[2] ? ({4'd3,w[3:0]} ^ y) : ({7'd0,v[i]} + m[i[1:0]])); q = q + 1; end v[4:2] <= ((m[0] >> i[1:0]) >> i[1:0]);  end
always @(posedge clk2) begin if ((a < b)) v[7:5] <= {4'd0,v[7:4]}; v[7:5] <= ((x + {4'd0,v[7:4]}) | b); v[7:5] <= ((m[i[1:0]] | b) >> i[1:0]);  end
always @(posedge clk) begin w[6:0] <= ((m[0] & w) + ({4'd3,w[3:0]} & {4'd3,w[3:0]}));  end
always @(posedge clk) begin for (int n = 0, q = i; n < 3; n++) begin if (n == 0 || v[1]) w[7] <= (b | ({4'd0,v[7:4]} | {7'd0,v[i]})); q = q + 1; end  end
always @(posedge clk2) begin m[i[1:0]][3:0] = (b & (a + y)); if (v[1]) m[i[1:0]][3:0] = ((b >> i[1:0]) | (a & y));  end
always @(posedge clk2) begin for (int n = 0, q = i; n < 4; n++) begin if (n == 0 || a[0]) m[i[1:0]][7:4] = b; q = q + 1; end for (int n = i; n < 7; n++) begin m[i[1:0]][7:4] = (b + (a & b)); end  o3 <= (a[2] ? b : {4'd0,v[7:4]}); end
always_comb begin x = (a[2] ? w : b); for (int n=0;n<8;n++) if (a[n]) begin x[n] = ~x[n]; if (b[n]) break; end end
always_comb begin y = x; if (e) y = (e ? a : x); y[2:0] = y[4:2]; end
assign o0 = v; assign o1 = w ^ y; assign o2 = m[i[1:0]]; assign o4 = m[0] ^ m[1] ^ m[2] ^ m[3] ^ x;
endmodule

module case_999530247(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [7:0] o_w0_o0, output [7:0] o_w0_o1, output [7:0] o_w0_o2, output [7:0] o_w0_o3, output [7:0] o_w0_o4, output [7:0] o_w1_o0, output [7:0] o_w1_o1, output [7:0] o_w1_o2, output [7:0] o_w1_o3, output [7:0] o_w1_o4);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [7:0] w0_o0;
  wire [7:0] w0_o1;
  wire [7:0] w0_o2;
  wire [7:0] w0_o3;
  wire [7:0] w0_o4;
  case_999530247_u0 u0(.clk(clk), .clk2(half), .rst(~late[1]), .a(bus0[11:4] ^ {d, e}), .b(bus0[14:7]), .i(bus0[17:15]), .e(bus0[3:3]), .o0(w0_o0), .o1(w0_o1), .o2(w0_o2), .o3(w0_o3), .o4(w0_o4));
  wire [63:0] bus1 = {w0_o0, w0_o1, w0_o2, w0_o3, w0_o4, bus0};
  wire [7:0] w1_o0;
  wire [7:0] w1_o1;
  wire [7:0] w1_o2;
  wire [7:0] w1_o3;
  wire [7:0] w1_o4;
  case_999530247_u0 u1(.clk(~clk), .clk2(clk2), .rst(~rst_n), .a(bus1[10:3] ^ {d, e}), .b(bus1[59:52] ^ {d, e}), .i(bus1[29:27]), .e(bus1[22:22] ^ {d, e}), .o0(w1_o0), .o1(w1_o1), .o2(w1_o2), .o3(w1_o3), .o4(w1_o4));
  wire some1 = w1_o0[0];
  assign o_w0_o0 = w0_o0;
  assign o_w0_o1 = w0_o1;
  assign o_w0_o2 = w0_o2;
  assign o_w0_o3 = w0_o3;
  assign o_w0_o4 = w0_o4;
  assign o_w1_o0 = w1_o0;
  assign o_w1_o1 = w1_o1;
  assign o_w1_o2 = w1_o2;
  assign o_w1_o3 = w1_o3;
  assign o_w1_o4 = w1_o4;
endmodule
