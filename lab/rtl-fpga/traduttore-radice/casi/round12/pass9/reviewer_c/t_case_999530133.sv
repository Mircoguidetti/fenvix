// piece gz
module case_999530133_u0(input clk, input rst, input rn, input [7:0] a, input [7:0] b, input [2:0] i, input [2:0] j, input e, output [11:0] ov, output [11:0] ow, output [31:0] om, output [7:0] oq, output [7:0] oz); // verilator no_inline_module

typedef struct packed { logic [2:0] h; logic v; logic [3:0] l; } st;
logic [11:0] v; logic [11:0] w; logic [7:0] m[4]; logic [7:0] q; st z; logic [7:0] u[2]; st s; logic [7:0] t;
function automatic [7:0] f0(input [7:0] x); f0 = x ^ 202; endfunction
function automatic [7:0] f1(input [7:0] x); begin if (x[6]) return x; f1 = 8'd104; end endfunction
function automatic [7:0] f2(input [7:0] x); begin for (int n=0;n<8;n++) f2[n] = x[7-n]; end endfunction
always @(posedge clk or posedge rst) begin begin automatic logic [7:0] tt = q; if (rst) begin v[2] <= 0; m[1] = 1; end else begin for (int n = 0; n < 3; n++) begin v[2] <= u[0]; end if (b[i]) begin if ((i == 3'd0)) begin m[1] = (({4'd0,w[11:8]} | {4'd0,z.l}) ^ z); end end else begin m[1] = (((a[3:0] > b[3:0]) ? b : q) | ({5'd0,i} & {j,i,2'd1})); end case (i[1:0]) 0: m[0][j] = 8'd116; 1: m[1] = ({4'd0,v[11:8]} + (e ? tt : m[1])); default: m[1] = (f0(8'd206) + b); endcase  end end end
always @(posedge clk) begin begin automatic logic [7:0] tt = {4'd0,z.l}; v[3] <= (e ? (m[1] - {j,i,2'd1}) : (tt & {7'd0,w[j]})); v[0] <= ({7'd0,w[j]} + (b & b));  end end
always @(posedge clk) begin for (int n = 0; n < 2; n++) begin v[1] <= ((w[7:0] & n[7:0]) + ({j,i,2'd1} ^ b)); end v[11:4] <= {5'd0,i}; v[11:4] <= ((v[3:0] != 0) ? {5'd0,z.h} : (b - b)); z.l[1:0] <= z;  end
always @(negedge clk) begin q <= (({j,i,2'd1} + m[i % 4]) - f0({4'd0,z.l}));  end
always @(posedge clk) begin begin automatic logic [7:0] tt = ({5'd0,z.h} << 1); z.l[3:2] <= (a & {4'd0,w[11:8]});  end end
assign u = '{q, v[7:0] + b};
assign t = ((a - m[1]) - (v[3:0] << 1));
sub_case_999530133_u0 #(6) s0(clk, f0({4'd0,v[11:8]}), w[5:0]); sub_case_999530133_u0 #(6) s1(clk, w[7:0] ^ t, w[11:6]);
assign ov = v; assign ow = w; assign oq = q ^ t; assign oz = z ^ u[a[0]]; assign om = {m[0],m[1],m[2],m[3]};
endmodule
module sub_case_999530133_u0 #(parameter P=4)(input clk, input [7:0] d, output logic [P-1:0] q); always_ff @(posedge clk) for (int n=0;n<P;n++) q[n] <= n==0 ? d[0] : q[n-1]; endmodule

// piece indexes
module case_999530133_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [0:0] q0, output reg [0:0] q1, output reg [3:0] q2, output reg [3:0] q3, output reg [3:0] q4); // verilator no_inline_module

  reg [0:0] m0 [0:30];
  reg [0:0] m1 [30:61];
  reg [3:0] m2 [16:22];
  reg [3:0] m3 [23:0];
  reg [3:0] m4 [16:0];
  always @(posedge clk) begin
    m0[0 + (d[15:8] % 31)] <= d[0:0];
    q0 <= m0[5 - i3u];
    m1[30 + (d[15:8] % 32)] <= d[0:0];
    q1 <= m1[i4u];
    m2[16 + (d[15:8] % 7)] <= d[3:0];
    q2 <= m2[i5s + 1];
    m3[0 + (d[15:8] % 24)] <= d[3:0];
    q3 <= m3[{i4u, 1'b0}];
    m4[0 + (d[15:8] % 17)] <= d[3:0];
    q4 <= m4[i3u];
  end
endmodule

module case_999530133(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [11:0] o_w0_ov, output [11:0] o_w0_ow, output [31:0] o_w0_om, output [7:0] o_w0_oq, output [7:0] o_w0_oz, output [0:0] o_w1_q0, output [0:0] o_w1_q1, output [3:0] o_w1_q2, output [3:0] o_w1_q3, output [3:0] o_w1_q4);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [11:0] w0_ov;
  wire [11:0] w0_ow;
  wire [31:0] w0_om;
  wire [7:0] w0_oq;
  wire [7:0] w0_oz;
  case_999530133_u0 u0(.clk(clk), .rst(~rst_n), .rn(bus0[14:14]), .a(bus0[23:16]), .b(bus0[19:12] ^ {d, e}), .i(bus0[17:15]), .j(bus0[17:15] ^ {d, e}), .e(bus0[23:23]), .ov(w0_ov), .ow(w0_ow), .om(w0_om), .oq(w0_oq), .oz(w0_oz));
  wire some0 = w0_ov[0];
  wire [95:0] bus1 = {w0_ov, w0_ow, w0_om, w0_oq, w0_oz, bus0};
  wire [0:0] w1_q0;
  wire [0:0] w1_q1;
  wire [3:0] w1_q2;
  wire [3:0] w1_q3;
  wire [3:0] w1_q4;
  case_999530133_u1 u1(.clk(half), .i1u(bus1[39:39]), .i1s(bus1[3:3] ^ {d, e}), .i2u(bus1[1:0]), .i2s(bus1[27:26]), .i3u(bus1[50:48]), .i3s(bus1[74:72] ^ {d, e}), .i4u(bus1[72:69]), .i4s(bus1[35:32]), .i5u(bus1[11:7]), .i5s(bus1[53:49] ^ {d, e}), .i6u(bus1[5:0]), .i6s(bus1[18:13]), .i7u(bus1[94:88]), .i7s(bus1[52:46] ^ {d, e}), .ka(bus1[72:65]), .kb(bus1[34:27]), .d(bus1[88:25]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3), .q4(w1_q4));
  wire some1 = w1_q0[0];
  assign o_w0_ov = w0_ov;
  assign o_w0_ow = w0_ow;
  assign o_w0_om = w0_om;
  assign o_w0_oq = w0_oq;
  assign o_w0_oz = w0_oz;
  assign o_w1_q0 = w1_q0;
  assign o_w1_q1 = w1_q1;
  assign o_w1_q2 = w1_q2;
  assign o_w1_q3 = w1_q3;
  assign o_w1_q4 = w1_q4;
endmodule
