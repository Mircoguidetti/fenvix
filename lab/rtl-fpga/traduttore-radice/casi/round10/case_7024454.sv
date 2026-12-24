module case_7024454_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [1:0] q0, output reg [32:0] q1, output reg signed [6:0] q2, output reg [6:0] q3, output reg [12:0] q4, output reg [7:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  wire signed [10:0] w0 = ((signed'(i6s) ? i7s : ((m[0]) <= (i5u))) ? int'((i3u ? i3u : i32u)) : {i6s, i7s});
  reg signed [8:0] v5;
  always @(posedge clk) begin
    m[i2u] <= i6s;
    q0 <= w0;
    q1 <= (3'sd2 ** i6u);
    q2 <= (&((8'sd128 / i5u)) << i9u);
    {q3} <= ((PS ~^ i9u) || +('1));
    q4 <= ((i32u << i32s) === ($signed(i9u) === (5'd9 && (i6u - i5s[3]))));
    v5 = fu(((~^(i2s)) - (i2s)), ((16) + (i5s[0]))); v5 >>= {PS, i4s}; q5 <= v5;
  end
endmodule


module case_7024454_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p, output logic [5:0] o_v6 [0:3]);
  reg [5:0] t1; always @(posedge clk or negedge rst_n) if (!rst_n) t1 = 6'h2a; else t1 = (en ? e : d);
  wire [5:0] w2 = (t1 | 6'd63);
  reg a3 = 0; always @(posedge clk2) a3 = ~a3;
  reg [5:0] t4; always @(posedge clk or negedge rst_n) if (!rst_n) t4 = 6'd0; else t4 = (e ^ 6'd63);
  reg [2:0] a5_n = 0; always @(posedge clk or negedge a3) if (!a3) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[2];
  reg [5:0] v6 [0:3], v6_d [0:3]; always_comb begin v6_d = v6; if (en) v6_d[w2[1:0]] = v6_d[w2[1:0]] + 1; if (a5) v6_d[d[1:0]] = e; end
  always_ff @(posedge clk or negedge a3) if (!a3) v6 <= '{default: 0}; else v6 <= v6_d; assign o_v6 = v6;
  reg [5:0] q7;
  always_ff @(negedge a5 iff en) if (((a5 ^ (~a5)) & a3)) q7 <= (a5 ? v6[0] : t4);
  assign o = {t1, w2, t4, v6[0], q7}; assign p = {en, sel, a3, a5};
endmodule

module case_7024454(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [197:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [1:0] w0_q0;
  wire [32:0] w0_q1;
  wire [6:0] w0_q2;
  wire [6:0] w0_q3;
  wire [12:0] w0_q4;
  wire [7:0] w0_q5;
  case_7024454_u0 u0(.clk(half), .i1u(bus0[14:14]), .i1s(bus0[2:2]), .i2u(bus0[12:11]), .i2s(bus0[2:1] ^ {d, e}), .i3u(bus0[8:6]), .i3s(bus0[10:8]), .i4u(bus0[6:3]), .i4s(bus0[20:17]), .i5u(bus0[13:9]), .i5s(bus0[4:0] ^ {d, e}), .i6u(bus0[9:4] ^ {d, e}), .i6s(bus0[8:3]), .i7u(bus0[10:4] ^ {d, e}), .i7s(bus0[10:4] ^ {d, e}), .i9u(bus0[16:8]), .i9s(bus0[17:9] ^ {d, e}), .i12u(bus0[15:4] ^ {d, e}), .i12s(bus0[20:9]), .i16u(bus0[22:7]), .i16s(bus0[17:2]), .i31u(bus0[23:0]), .i31s(bus0[23:0]), .i32u(bus0[23:0]), .i32s(bus0[23:0]), .i33u(bus0[23:0]), .i33s(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3), .q4(w0_q4), .q5(w0_q5));
  wire [93:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, w0_q4, w0_q5, bus0};
  wire [29:0] w1_o;
  wire [3:0] w1_p;
  case_7024454_u1 u1(.clk(half), .clk2(half), .rst_n(late[1]), .en(bus1[69:69] ^ {d, e}), .sel(bus1[56:56]), .d(bus1[6:1] ^ {d, e}), .e(bus1[25:20]), .o(w1_o), .p(w1_p), .o_v6());
  wire [127:0] bus2 = {w1_o, w1_p, bus1};
  wire [1:0] w2_q0;
  wire [32:0] w2_q1;
  wire [6:0] w2_q2;
  wire [6:0] w2_q3;
  wire [12:0] w2_q4;
  wire [7:0] w2_q5;
  case_7024454_u0 u2(.clk(clk), .i1u(bus2[90:90] ^ {d, e}), .i1s(bus2[91:91]), .i2u(bus2[34:33]), .i2s(bus2[26:25]), .i3u(bus2[40:38] ^ {d, e}), .i3s(bus2[67:65]), .i4u(bus2[38:35] ^ {d, e}), .i4s(bus2[70:67]), .i5u(bus2[52:48]), .i5s(bus2[10:6] ^ {d, e}), .i6u(bus2[34:29]), .i6s(bus2[13:8]), .i7u(bus2[68:62]), .i7s(bus2[62:56]), .i9u(bus2[114:106]), .i9s(bus2[98:90]), .i12u(bus2[107:96]), .i12s(bus2[116:105]), .i16u(bus2[47:32]), .i16s(bus2[25:10]), .i31u(bus2[100:70]), .i31s(bus2[127:97]), .i32u(bus2[91:60]), .i32s(bus2[115:84]), .i33u(bus2[71:39]), .i33s(bus2[123:91]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3), .q4(w2_q4), .q5(w2_q5));
  assign o = {w2_q0, w2_q1, w2_q2, w2_q3, w2_q4, w2_q5, bus2};
endmodule
