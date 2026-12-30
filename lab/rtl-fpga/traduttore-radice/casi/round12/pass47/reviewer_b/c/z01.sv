// pull-ups, tri1, open drain with three drivers, a bus with keepers in submodules, z in a comparison and in a casez
module z01_o(inout wire s, input logic d); assign s = d ? 1'bz : 1'b0; endmodule
module z01_t(output tri [3:0] o, input logic [3:0] d, input logic e); assign o = e ? d : 4'hz; endmodule
module z01(input logic clk, input logic [2:0] d, input logic [3:0] a, b, input logic [1:0] e, output logic s, output logic [3:0] y, z, w, output logic k, m);
  tri1 sda; z01_o u0(sda, d[0]), u1(sda, d[1]), u2(sda, d[2]); assign s = sda;
  wire [3:0] t; pullup p [3:0] (t); z01_t v0(t, a, e[0]), v1(t, b, e == 2'b10); always_ff @(posedge clk) y <= t;
  tri0 [3:0] g; assign g = e[1] ? a & b : 'z; assign z = g; wire [3:0] f; bufif1 bf [3:0] (f, a, e[0]); notif0 (f[0], b[0], e[0]); pulldown (f[3]); assign w = {f[3], a[2:1], f[0]};
  logic q; always_ff @(posedge clk) q <= sda & k; assign k = (t === 4'hf), m = q;
endmodule
