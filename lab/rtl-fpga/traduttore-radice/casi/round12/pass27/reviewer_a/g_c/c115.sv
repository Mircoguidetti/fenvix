//C clk=2
module p_c115(input clk, input [3:0] n, input signed [3:0] sn, input [7:0] v, input [70:0] w, output logic [15:0] o, output logic [7:0] u);
  logic [7:0] h; always_ff @(posedge clk) h <= v; localparam logic [7:0] K = 8'h2a;
  assign o = ((w[(sn + 0) +: 8] / n) | w[((n[1:0] ^ n) + 64) +: 8]);
  assign u = 8'(h[8 +: 8]);
endmodule
module c115(input clk, input z, input [7:0] a, input signed [7:0] s, input [70:0] w, output logic [15:0] o0,o1,o2,o3,o4, output [7:0] u0,u1);
typedef struct packed {logic [3:0] x; logic [3:0] y;} s_t; typedef enum logic [3:0] {A0 = 0, A1 = 9, A2 = 3} e_t;
s_t st; assign st.x = 15; assign st.y = a[3:0];
logic [3:0] ar [3]; assign ar[0] = 7; assign ar[1] = a[7:4]; assign ar[2] = 12;
e_t en; assign en = A1;
logic [3:0] rg = 15; always_ff @(posedge clk) if (z) rg <= rg;
wire [7:0] cc = {4'd0, a[3:0]}; wire [3:0] c4 = cc[7:4];
wire [3:0] fo = a[3:0] & 4'd0; wire [3:0] fx = a[3:0] ^ a[3:0]; wire [3:0] fd = z ? 4'd3 : 4'd3;
function automatic logic [3:0] fn(input logic [3:0] q); fn = q & 0; for (int i = 0; i < 2; i++) fn = fn + 0; endfunction wire [3:0] fw = fn(a[3:0]);
logic [3:0] lt; always_latch if (z) lt = 9; logic [3:0] nv; logic signed [3:0] sg; assign sg = -1;
logic [7:0] h; always_ff @(posedge clk) h <= a; logic [70:0] hw; always_ff @(posedge clk) hw <= w;
p_c115 i0(clk, cc[7:4], a[3:0], a, w, o3, u0);
p_c115 i1(clk, nv, a[3:0], h, w, o4, u1);
assign o0 = (z ? (z ? ((4'b1x0x % fn(a[3:0])) || 0) : ((4'b1x0x % fn(a[3:0])) || 0)) : fn(a[3:0]));
always_ff @(posedge clk) o1 <= ((w[((sg + 5) + 0) +: 3] % 0) / (s[(ar[fo[0]] - 3) -: 4] << 1));
always_comb begin o2 = {hw[((cc[7:4] ^ en) + 64) +: 3], fx}; if ((z ? 4'b1x0x : ar[2])) o2 = ((h % fw) | s[(cc[7:4] + 5)]); end
endmodule
