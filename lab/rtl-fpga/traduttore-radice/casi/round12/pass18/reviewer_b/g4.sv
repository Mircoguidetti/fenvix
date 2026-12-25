interface Bus #(parameter int WIDTH = 31); logic [WIDTH-1:0] data; modport mp(input data); endinterface
module od(Bus.mp ports[2], output [15:0] n, output [7:0] y); assign n = {8'($bits(ports[1].data)), 8'($bits(ports[0].data))}; assign y = ports[0].data[7:0] ^ ports[1].data[7:0]; endmodule
module t_ifb(input [7:0] a, b, output [15:0] n, output [7:0] y, output bad); Bus #(.WIDTH(8)) bs[2](); assign bs[0].data = a; assign bs[1].data = b; od o(bs, n, y); assign bad = n != 16'h0808 || y != (a ^ b); endmodule
module t_cat(input clk, input [7:0] a, output logic [7:0] y, output bad); logic [7:0] dl [4]; logic [7:0] g [4];
 always @(posedge clk) dl = {a, dl[0:2]}; assign y = dl[3]; always @(posedge clk) begin g[3] <= g[2]; g[2] <= g[1]; g[1] <= g[0]; g[0] <= a; end assign bad = y != g[3]; endmodule
module t_row(input clk, input [7:0] a, b, output logic [15:0] y, output bad); logic [7:0] w [3][2]; logic [15:0] g [3];
 always @(posedge clk) begin w[1:2] = w[0:1]; w[0] = '{a, b}; end assign y = {w[2][0], w[2][1]}; always @(posedge clk) begin g[2] <= g[1]; g[1] <= g[0]; g[0] <= {a, b}; end assign bad = y != g[2]; endmodule
module t_winc(input clk, input [7:0] a, b, c, output logic [23:0] y, output bad);  // sort network of three, whole array swaps
 logic [7:0] v [3]; always_comb begin v = '{a, b, c}; if (v[0] > v[1]) v[0:1] = '{v[1], v[0]}; if (v[1] > v[2]) v[1:2] = '{v[2], v[1]}; if (v[0] > v[1]) v[0:1] = '{v[1], v[0]}; end assign y = {v[0], v[1], v[2]}; assign bad = v[0] > v[1] || v[1] > v[2]; endmodule
module t_task(input [7:0] a, b, output [15:0] y, output bad); typedef logic [7:0] p_t [2]; task automatic sw(inout p_t x); x = '{x[1], x[0]}; endtask p_t v; always_comb begin v = '{a, b}; sw(v); end assign y = {v[0], v[1]}; assign bad = y != {b, a}; endmodule
module t_fnl(input [7:0] a, b, c, d, output [31:0] y, output bad); function automatic logic [31:0] f(input [7:0] a, b, c, d); logic [7:0] s [4]; s = '{a, b, c, d}; s = '{s[3], s[0], s[1], s[2]}; return {s[0], s[1], s[2], s[3]}; endfunction assign y = f(a, b, c, d); assign bad = y != {d, a, b, c}; endmodule
module t_lfsr(input clk, input rst, output [31:0] y, output bad); // state words, xorshift128 style
 logic [31:0] s [0:3]; logic [31:0] x, y0, z, w, t; always_ff @(posedge clk) if (rst) begin s = '{32'd1, 32'd2, 32'd3, 32'd4}; end else begin automatic logic [31:0] n = s[0] ^ (s[0] << 11); n = n ^ (n >> 8) ^ s[3] ^ (s[3] >> 19); s = '{s[1], s[2], s[3], n}; end assign y = s[3];
 assign t = x ^ (x << 11); always_ff @(posedge clk) if (rst) {x, y0, z, w} <= {32'd1, 32'd2, 32'd3, 32'd4}; else begin x <= y0; y0 <= z; z <= w; w <= t ^ (t >> 8) ^ w ^ (w >> 19); end assign bad = y != w; endmodule
module t_lfsr2(input clk, input rst, input [31:0] k, output [31:0] y, output bad); // the other way round
 logic [31:0] s [0:3]; logic [31:0] a, b, c, d; always_ff @(posedge clk) if (rst) s = '{0, 0, 0, 0}; else s = '{s[3] + k, s[0], s[1], s[2]}; assign y = s[3];
 always_ff @(posedge clk) if (rst) {a, b, c, d} <= 0; else begin a <= d + k; b <= a; c <= b; d <= c; end assign bad = y != d; endmodule
module t_strd(input [3:0] a, output [15:0] y, output bad); typedef struct packed { logic [7:0] h; logic [1:0][3:0] n; } s_t; s_t s; assign s = '{default: 4'd3}; assign y = s; assign bad = y != 16'h0333; endmodule
module t_ascs(input [2:0] a, output [3:0] y, output bad); typedef struct packed { logic v; logic [0:2] n; } s_t; s_t s; assign s = '{v: 1'b1, n: '{a[2], a[1], a[0]}}; assign y = s; assign bad = y != {1'b1, a}; endmodule
module t_ascff(input clk, input rst, input d, output logic [0:3] y, output bad); logic [3:0] g; always_ff @(posedge clk) if (rst) begin y <= '{1, 0, 0, 0}; g <= 4'b1000; end else begin y <= {y[3], y[0:2]}; g <= {g[0], g[3:1]}; end assign bad = y != g; endmodule
module t_wide(input clk, input [79:0] a, output [79:0] y, output bad); logic [79:0] dl [4]; logic [79:0] g [4];
 always @(posedge clk) begin dl[1:3] = dl[0:2]; dl[0] = a; end assign y = dl[3]; always @(posedge clk) begin g[3] <= g[2]; g[2] <= g[1]; g[1] <= g[0]; g[0] <= a; end assign bad = y != g[3]; endmodule
