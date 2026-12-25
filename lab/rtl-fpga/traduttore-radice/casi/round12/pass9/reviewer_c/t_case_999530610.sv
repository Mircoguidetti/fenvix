// piece gy2
module case_999530610_u0(input clk, input rst, input [7:0] a, input [7:0] b, input [2:0] i, input e, output [7:0] o0, output [7:0] o1, output [7:0] o2, output logic [7:0] o3, output [7:0] o4);
logic [7:0] v, w, x; logic [7:0] m[4]; logic d, g, l; logic [7:0] y; wire gk;
always_latch if (!clk) l <= e; assign gk = clk & l; always @(posedge clk) d <= a[0];
always @(negedge clk) begin v[1:0] <= ((m[i[1:0]] >> i[1:0]) | w); for (int n = 0, q = i; n < 4; n++) begin if (n == 0 || b[7]) v[1:0] <= x; q = q + 1; end if (e) v[1:0] <= (w ^ a); else v[1:0] <= ({7'd0,v[i]} & {7'd0,d});  end
always @(negedge clk) begin for (int n = i; n < 7; n++) begin v[4:2] <= (e ? ({4'd3,w[3:0]} ^ {7'd0,v[i]}) : (a[2] ? v : {7'd0,d})); end  end
always @(negedge clk) begin if (i[0]) v[7:5] <= v; else v[7:5] <= ({5'd0,i} >> i[1:0]); if (e) v[7:5] <= {7'd0,v[i]}; else v[7:5] <= (m[0] + y);  end
always @(negedge clk) begin w[2] <= ((y >> i[1:0]) >> i[1:0]);  end
always @(negedge clk) begin if ((i == 3)) w[7] <= ({7'd0,v[i]} >> i[1:0]);  end
always @(posedge gk) begin m[i[1:0]] = (a[2] ? m[0] : ({4'd3,w[3:0]} + {4'd3,w[3:0]})); m[i[1:0]] = ({7'd0,v[i]} & ({7'd0,v[i]} >> i[1:0]));  end
always_comb o3 = v ^ m[1];
always_comb begin x[3:0] = v[3:0]; x[7:4] = 0; if (e) x[i] = w[i]; end
assign y = x + (v + b);
assign o0 = v; assign o1 = w ^ y; assign o2 = m[i[1:0]]; assign o4 = m[0] ^ m[1] ^ m[2] ^ m[3] ^ x;
endmodule

// piece garr
module case_999530610_u1(input clk, input rst, input [3:0] we, input [0:0] a, input [0:0] b, input [23:0] d, input [23:0] e, output [23:0] q, output [23:0] p, output reg [23:0] t, output [23:0] x);
  reg [23:0] m0 [0:1];
  integer i, j;
  always @(posedge clk) begin for (i = 0; i < 2; i = i + 1) if (we[i%4]) m0[i][10:0] <= d[10:0]; for (i = 0; i < 2; i = i + 1) if (we[i%4]) m0[i][10:0] <= e[10:0]; end
  always @(negedge clk) begin if (we[1]) m0[a][14:11] <= m0[b][14:11]; if (we[1]) m0[(a+1'd1)][14:11] <= e[14:11]; if (we[3]) m0[0][14:11] <= e[14:11]; end
  always @(posedge clk) begin if (we[1]) m0[0][23:15] <= (d[23:15]^e[23:15]); case (we[1:0]) 0: m0[a][23:15] <= (d[23:15]^e[23:15]); 1, 2: m0[(a+1'd1)][23:15] <= m0[a^b][23:15]; default: ; endcase if (we[2]) m0[a][23:15] <= e[23:15]; end
  always @(posedge clk) begin case (we[1:0]) 0: m0[a][3:0] <= (d[3:0]^e[3:0]); 1, 2: m0[a][3:0] <= d[3:0]; default: ; endcase if (we[1]) m0[a][3:0] <= (d[3:0]^e[3:0]); end
  always @(posedge clk) begin if (we[3]) m0[b][13:4] <= ~e[13:4]; for (i = 0; i < 2; i = i + 1) if (we[i%4]) m0[i][13:4] <= ~e[13:4]; case (we[1:0]) 0: m0[a^b][13:4] <= m0[a][13:4]; 1, 2: m0[a^b][13:4] <= (d[13:4]^e[13:4]); default: ; endcase end
  always @(negedge clk) begin if (we[0]) m0[0][23:14] <= ~e[23:14]; end
  assign q = m0[a]; assign p = m0[b] ^ m0[a^b];
  always @(posedge clk) t <= m0[(a+1'd1)];
  assign x = (m0[0] << 0) ^ (m0[1] << 1);
endmodule

module case_999530610(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [7:0] o_w0_o0, output [7:0] o_w0_o1, output [7:0] o_w0_o2, output [7:0] o_w0_o3, output [7:0] o_w0_o4, output [23:0] o_w1_q, output [23:0] o_w1_p, output [23:0] o_w1_t, output [23:0] o_w1_x);
  wire [23:0] bus0 = {d, e};
  wire [7:0] w0_o0;
  wire [7:0] w0_o1;
  wire [7:0] w0_o2;
  wire [7:0] w0_o3;
  wire [7:0] w0_o4;
  case_999530610_u0 u0(.clk(clk2), .rst(~bus0[16]), .a(bus0[14:7]), .b(bus0[19:12]), .i(bus0[5:3] ^ {d, e}), .e(bus0[15:15]), .o0(w0_o0), .o1(w0_o1), .o2(w0_o2), .o3(w0_o3), .o4(w0_o4));
  wire some0 = w0_o0[0];
  wire [63:0] bus1 = {w0_o0, w0_o1, w0_o2, w0_o3, w0_o4, bus0};
  wire [23:0] w1_q;
  wire [23:0] w1_p;
  wire [23:0] w1_t;
  wire [23:0] w1_x;
  case_999530610_u1 u1(.clk(clk), .rst(~rst_n), .we(bus1[5:2] ^ {d, e}), .a(bus1[49:49]), .b(bus1[62:62]), .d(bus1[31:8] ^ {d, e}), .e(bus1[51:28]), .q(w1_q), .p(w1_p), .t(w1_t), .x(w1_x));
  assign o_w0_o0 = w0_o0;
  assign o_w0_o1 = w0_o1;
  assign o_w0_o2 = w0_o2;
  assign o_w0_o3 = w0_o3;
  assign o_w0_o4 = w0_o4;
  assign o_w1_q = w1_q;
  assign o_w1_p = w1_p;
  assign o_w1_t = w1_t;
  assign o_w1_x = w1_x;
endmodule
