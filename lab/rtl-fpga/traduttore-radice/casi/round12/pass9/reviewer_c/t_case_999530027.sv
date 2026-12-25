// piece gcase
module case_999530027_u0(input clk, input hi, input [2:0] k, input [63:0] a, output [63:0] o);
  wire [30:0] s; assign s = {31{1'b0}} | (31'(k) << 12) | (hi ? 31'h36837fc1 & ~(31'd7 << 12) : 31'd0);
  logic [63:0] q0;
  always_comb begin q0 = a; priority case (s) // synopsys parallel_case
 31'b1010111110010000001101011110100: q0= 64'ha1574170d2d1530f; 31'b0000000000000000111000000000000, 31'b0000000000000000101000000000000: q0= 64'h7e4ad0e35848d6f2; default: q0= 64'h55a4aff0fe805fa4; endcase end
  assign o = {q0};
endmodule

// piece gy2
module case_999530027_u1(input clk, input clk2, input rst, input [7:0] a, input [7:0] b, input [2:0] i, input e, output [7:0] o0, output [7:0] o1, output [7:0] o2, output logic [7:0] o3, output [7:0] o4);
logic [7:0] v, w, x; logic [7:0] m[4]; logic d, g, l; logic [7:0] y; wire gk;
always @(posedge clk) d <= a[1]; assign gk = v[0];
always @(posedge clk) begin v[1:0] = b;  end
always @(posedge clk2) begin if (e) v[4:2] = m[0]; if (a[0]) v[4:2] = (e ? (b ^ {4'd0,v[7:4]}) : (e ? {5'd0,i} : v)); if ((i == 3)) v[4:2] = ((x ^ {5'd0,i}) | (m[0] + {5'd0,i})); else v[4:2] = ({4'd0,v[7:4]} & m[0]);  end
always @(posedge clk) begin if (w[7]) v[7:5] = (e ? (b | y) : (y & y)); if (w[7]) v[7:5] = a;  end
always @(posedge clk) begin w[3:0] = ((a[2] ? {7'd0,d} : b) >> i[1:0]); if (e) w[3:0] = (e ? w : {7'd0,v[i]}); else w[3:0] = (a[2] ? {7'd0,d} : w);  end
always @(posedge clk) begin if (b[7]) w[7:4] = ({5'd0,i} + w); if (i[0]) w[7:4] = (w + b); w[7:4] = (a[2] ? (v ^ {7'd0,d}) : (a | {4'd0,v[7:4]}));  end
always @(posedge clk) begin m[0] <= ({4'd0,v[7:4]} >> i[1:0]); m[0] <= (({5'd0,i} & {4'd0,v[7:4]}) & (e ? y : x));  end
always @(negedge clk) begin if (a[0]) m[1] <= x; m[1] <= (a[2] ? (w | {7'd0,v[i]}) : (a | v)); if (e) m[{1'b1,i[0]}] <= ((y | {7'd0,d}) >> i[1:0]);  end
always_comb o3 = v ^ m[1];
always_comb begin x[3:0] = v[3:0]; x[7:4] = 0; if (e) x[i] = w[i]; end
always_comb begin y = x; if (e) y = (v ^ x); y[2:0] = y[4:2]; end
assign o0 = v; assign o1 = w ^ y; assign o2 = m[i[1:0]]; assign o4 = m[0] ^ m[1] ^ m[2] ^ m[3] ^ x;
endmodule

module case_999530027(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [63:0] o_w0_o, output [7:0] o_w1_o0, output [7:0] o_w1_o1, output [7:0] o_w1_o2, output [7:0] o_w1_o3, output [7:0] o_w1_o4);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [63:0] w0_o;
  case_999530027_u0 u0(.clk(half), .hi(bus0[19:19] ^ {d, e}), .k(bus0[12:10]), .a(bus0[23:0]), .o(w0_o));
  wire some0 = w0_o[0];
  wire [87:0] bus1 = {w0_o, bus0};
  wire [7:0] w1_o0;
  wire [7:0] w1_o1;
  wire [7:0] w1_o2;
  wire [7:0] w1_o3;
  wire [7:0] w1_o4;
  case_999530027_u1 u1(.clk(clk), .clk2(gate2), .rst(~rst_n), .a(bus1[34:27] ^ {d, e}), .b(bus1[62:55] ^ {d, e}), .i(bus1[51:49]), .e(bus1[39:39]), .o0(w1_o0), .o1(w1_o1), .o2(w1_o2), .o3(w1_o3), .o4(w1_o4));
  wire some1 = w1_o0[0];
  assign o_w0_o = w0_o;
  assign o_w1_o0 = w1_o0;
  assign o_w1_o1 = w1_o1;
  assign o_w1_o2 = w1_o2;
  assign o_w1_o3 = w1_o3;
  assign o_w1_o4 = w1_o4;
endmodule
