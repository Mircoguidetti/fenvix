//C clk=2
module p_c3032(input clk, input [3:0] n, input signed [3:0] sn, input [7:0] v, input [70:0] w, output logic [15:0] o, output logic [7:0] u);
  logic [7:0] h; always_ff @(posedge clk) h <= v; localparam logic [7:0] K = 8'h74;
  assign o = (K[sn +: 8] | v[(K[3:0] - 3) -: 4]);
  assign u = ((h % -1) || n);
endmodule
module c3032(input clk, input z, input [7:0] a, input signed [7:0] s, input [70:0] w, output logic [15:0] o0,o1,o2,o3,o4, output [7:0] u0,u1);
typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; typedef enum logic [3:0] {A0 = 0, A1 = 9, A2 = 3} e_t;
s_t st; assign st.x = 0; assign st.y = a[3:0];
logic [3:0] ar [3]; assign ar[0] = 3; assign ar[1] = a[7:4]; assign ar[2] = 0;
e_t en; assign en = A1;
logic [3:0] rg = 0; always_ff @(posedge clk) if (z) rg <= rg;
wire [7:0] cc = {4'd0, a[3:0]}; wire [3:0] c4 = cc[7:4];
wire [3:0] fo = a[3:0] & 4'd0; wire [3:0] fx = a[3:0] ^ a[3:0]; wire [3:0] fd = z ? 4'd15 : 4'd15;
function automatic logic [3:0] fn(input logic [3:0] q); fn = q & 0; for (int i = 0; i < 2; i++) fn = fn + 4; endfunction wire [3:0] fw = fn(a[3:0]);
logic [3:0] lt; always_latch if (z) lt = 9; logic [3:0] nv; logic signed [3:0] sg; assign sg = -1;
logic [7:0] h; always_ff @(posedge clk) h <= a; logic [70:0] hw; always_ff @(posedge clk) hw <= w;
p_c3032 i0(clk, fd, a[3:0], a, w, o3, u0);
p_c3032 i1(clk, cc[7:4], sg, h, w, o4, u1);
assign o0 = (a[(st.x * 2) +: 3] - (a[(fn(a[3:0]) - 3) -: 4] ? (st[(sg * 2) +: 8] - st) : fx));
always_ff @(posedge clk) o1 <= (st[st.x +: 8] < st[st.x +: 8]);
always_comb begin o2 = (w[((en + 5) + 68)] - {hw[(7 + 60) -: 4], en}); if (4'(hw[(15 + 68) +: 3])) o2 = ((s / st.x) * ((h / fx) * h[9 -: 4])); end
endmodule
