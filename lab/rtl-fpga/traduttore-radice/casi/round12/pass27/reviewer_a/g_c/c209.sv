//C clk=2
module p_c209(input clk, input [3:0] n, input signed [3:0] sn, input [7:0] v, input [70:0] w, output logic [15:0] o, output logic [7:0] u);
  logic [7:0] h; always_ff @(posedge clk) h <= v; localparam logic [7:0] K = 8'hf3;
  assign o = (h[(n[1:0] ^ sn)] - (K[(n * 2) +: 3] << sn));
  assign u = (h - h[n +: 3]);
endmodule
module c209(input clk, input z, input [7:0] a, input signed [7:0] s, input [70:0] w, output logic [15:0] o0,o1,o2,o3,o4, output [7:0] u0,u1);
typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; typedef enum logic [3:0] {A0 = 0, A1 = 9, A2 = 3} e_t;
s_t st; assign st.x = 0; assign st.y = a[3:0];
logic [3:0] ar [3]; assign ar[0] = 0; assign ar[1] = a[7:4]; assign ar[2] = 12;
e_t en; assign en = A2;
logic [3:0] rg = 9; always_ff @(posedge clk) if (z) rg <= rg;
wire [7:0] cc = {4'd0, a[3:0]}; wire [3:0] c4 = cc[7:4];
wire [3:0] fo = a[3:0] & 4'd0; wire [3:0] fx = a[3:0] ^ a[3:0]; wire [3:0] fd = z ? 4'd1 : 4'd1;
function automatic logic [3:0] fn(input logic [3:0] q); fn = q & 0; for (int i = 0; i < 2; i++) fn = fn + 4; endfunction wire [3:0] fw = fn(a[3:0]);
logic [3:0] lt; always_latch if (z) lt = 9; logic [3:0] nv; logic signed [3:0] sg; assign sg = -1;
logic [7:0] h; always_ff @(posedge clk) h <= a; logic [70:0] hw; always_ff @(posedge clk) hw <= w;
p_c209 i0(clk, nv, fo, a, w, o3, u0);
p_c209 i1(clk, fx, sg, h, w, o4, u1);
assign o0 = (w[(fd + 68) +: 3] * (h % ar[2]));
always_ff @(posedge clk) o1 <= (st[(fo ^ sg) +: 3] ? st[(fd * 2) +: 3] : st[(fd * 2) +: 3]);
always_comb begin o2 = ({s[(fo ^ fn(a[3:0])) -: 4], fo} * (s[(sg * 2) +: 3] | (8'hxx - ar[0]))); if ((h[15 +: 8] >= 0)) o2 = ((fx ** -1) * (h[cc[7:4] +: 8] >= 4'd9)); end
endmodule
