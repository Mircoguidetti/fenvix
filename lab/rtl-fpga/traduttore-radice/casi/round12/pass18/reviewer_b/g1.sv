module t_swap(input clk, input [7:0] a, b, c, output logic [23:0] y, output [23:0] ok, output bad);
  logic [7:0] v [1:3]; logic [23:0] g;
  always_ff @(posedge clk) begin v = '{a, b, c}; v = '{v[3], v[2], v[1]}; y <= {v[1], v[2], v[3]}; g <= {c, b, a}; end
  assign ok = g; assign bad = y != g; endmodule
module t_shift(input clk, input [7:0] a, output logic [7:0] y, output bad);
  logic [7:0] sr [0:3]; logic [31:0] g;
  always_ff @(posedge clk) begin sr[1:3] = sr[0:2]; sr[0] = a; y <= sr[3]; end
  logic [7:0] h; always_ff @(posedge clk) begin g <= {g[23:0], a}; h <= g[23:16]; end assign bad = y != h; endmodule
module t_shiftd(input clk, input [7:0] a, output logic [7:0] y, output bad);
  logic [7:0] sr [3:0]; logic [31:0] g;
  always_ff @(posedge clk) begin sr[3:1] = sr[2:0]; sr[0] = a; y <= sr[3]; end
  logic [7:0] h; always_ff @(posedge clk) begin g <= {g[23:0], a}; h <= g[23:16]; end assign bad = y != h; endmodule
module t_shiftnb(input clk, input [7:0] a, output logic [7:0] y, output bad);
  logic [7:0] sr [3:0]; logic [31:0] g;
  always_ff @(posedge clk) begin sr[3:1] <= sr[2:0]; sr[0] <= a; end assign y = sr[3];
  always_ff @(posedge clk) begin g <= {g[23:0], a}; end assign bad = y != g[31:24]; endmodule
module t_rot(input [7:0] a, b, c, d, output [31:0] y, output bad);
  logic [7:0] v [4]; always_comb begin v = '{a, b, c, d}; v = '{v[1], v[2], v[3], v[0]}; end
  assign y = {v[0], v[1], v[2], v[3]}; assign bad = y != {b, c, d, a}; endmodule
module t_asc(input a, b, c, d, output [0:3] y, output bad);
  logic [0:3] v; assign v = '{a, b, c, d}; assign y = v; assign bad = {v[0], v[1], v[2], v[3]} != {a, b, c, d}; endmodule
module t_asc2(input [2:0] s, output y, output bad);
  localparam logic [0:7] LUT = '{1, 0, 0, 1, 0, 1, 0, 0}; assign y = LUT[s]; assign bad = y != (s == 0 || s == 3 || s == 5); endmodule
module t_edges(input clk, input [3:0] btn, output logic [3:0] y, output bad);
  logic [3:0] prev, g; always_ff @(posedge clk) begin prev <= btn; g <= btn & ~prev; end
  for (genvar i = 0; i < 4; i++) begin : lane wire b = btn[i]; always_ff @(posedge clk) y[i] <= $rose(b); end
  assign bad = y != g; endmodule
module t_past(input clk, input [15:0] d, output logic [15:0] y, output bad);
  logic [15:0] p, g; always_ff @(posedge clk) begin p <= d; g <= p; end
  for (genvar i = 0; i < 2; i++) begin : lane logic [7:0] v; assign v = d[8*i +: 8]; always_ff @(posedge clk) y[8*i +: 8] <= $past(v); end
  assign bad = y != g; endmodule
module t_dflt(input [3:0] a, output [15:0] y, output bad);
  typedef logic [1:0][3:0] row_t; row_t [1:0] r; assign r = '{default: 4'd5}; assign y = r; assign bad = y != 16'h5555; endmodule
module t_dflt2(input clk, input rst, input [3:0] a, input [1:0] i, output logic [15:0] y, output bad);
  logic [3:0][3:0] r; logic [1:0][1:0][3:0] q; always_ff @(posedge clk) if (rst) begin r <= '{default: 4'd1}; q <= '{default: 1}; end else begin r[i] <= a; q[i[1]][i[0]] <= a; end
  assign y = q; assign bad = q != r; endmodule
module src(input [6:0] data, output [6:0] value); assign value = ~data; endmodule
module t_isl(input [6:0] a, b, output [27:0] y, output bad); wire [6:0] d [2] = '{a, b}; wire [6:0] o [1:4]; assign o[1] = 1, o[4] = 4;
  src u [1:0] (.data(d), .value(o[2:3])); assign y = {o[1], o[2], o[3], o[4]}; assign bad = y != {7'd1, ~a, ~b, 7'd4}; endmodule
module t_pidx(input clk, input [7:0] d, input [2:0] i, output logic y, output bad);
  logic p, g; always_ff @(posedge clk) begin p <= d[i]; g <= p; y <= $past(d[i]); end assign bad = y != g; endmodule
module t_wrev(input [129:0] a, output [129:0] y, output bad); logic [64:0] b [1:0]; wire [64:0] w [0:1]; assign b[1] = a[129:65], b[0] = a[64:0]; assign w = b; assign y = {w[0], w[1]}; assign bad = y != a; endmodule
