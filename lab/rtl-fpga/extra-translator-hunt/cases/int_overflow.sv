//@ io_mul_top - clk=2
module io_mul_top(input clk, input we, input a, input [15:0] d, output q, r, s, output [31:0] t);
  logic [15:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 32'(m[0]) * 32'(m[1]) >= 32'h8000_0000; assign r = 32'(m[0]) * 32'(m[1]) > 32'h7fff_ffff; assign s = 32'(m[0]) * 32'(m[1]) == 32'hfffe_0001; assign t = 32'(m[0]) * 32'(m[1]);
endmodule
//@ io_mul_shift_wire - clk=2
module io_mul_shift_wire(input clk, input we, input a, input [15:0] d, output [31:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] p = m[0] * m[1]; assign q = p >> 16;
endmodule
//@ io_mul_high - clk=2
module io_mul_high(input clk, input we, input a, input [15:0] d, output [15:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] p = m[0] * m[1]; assign q = p[31:16];
endmodule
//@ io_mul_acc - clk=2
module io_mul_acc(input clk, input we, input a, input [15:0] d, output logic [39:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= q + 40'(32'(m[0]) * 32'(m[1])); end
endmodule
//@ io_mul_wide - clk=2
module io_mul_wide(input clk, input we, input a, input [15:0] d, input [95:0] k, output logic [95:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[20 +: 32] <= m[0] * m[1]; end
endmodule
//@ io_square - clk=2
module io_square(input clk, input we, input a, input [15:0] d, output logic q, r);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = m[0] * m[0]; assign q = p[31]; assign r = p > 32'h9000_0000;
endmodule
//@ io_mul_cmp_const - clk=2
module io_mul_cmp_const(input clk, input we, input a, input [15:0] d, output logic q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[0] * m[1] > 32'h8000_0000; end
endmodule
//@ io_mul_add - clk=2
module io_mul_add(input clk, input we, input a, input [15:0] d, output logic [31:0] q, output z);
  logic [15:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[{a, d[0]}] <= d; end
  assign q = 32'(m[0]) * 32'(m[1]) + 32'(m[2]) * 32'(m[3]); assign z = q < 32'(m[2]);
endmodule
//@ io_shl_top - clk=2
module io_shl_top(input clk, input we, input a, input [15:0] d, output logic [31:0] q, output z);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = 32'(m[0]) << 16; assign q = p >> 20; assign z = p > (32'(m[1]) << 16);
endmodule
//@ io_cat_top - clk=2
module io_cat_top(input clk, input we, input a, input [15:0] d, output logic [31:0] q, output y, z);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = {m[0], m[1]}, r = {m[1], m[0]}; assign q = p >> 5; assign z = p < r; assign y = {m[0], m[1]} > {m[1], m[0]};
endmodule
//@ io_cat_wide - clk=2
module io_cat_wide(input clk, input we, input a, input [15:0] d, input [95:0] k, output logic [95:0] q);
  logic [15:0] m [0:1]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[20 +: 32] <= {m[0], m[1]}; end
endmodule
//@ io_cat_bytes - clk=2
module io_cat_bytes(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q, output z);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; end
  wire [31:0] p = {m[0], m[1], m[2], m[3]}; assign q = p >> 5; assign z = p < {m[3], m[2], m[1], m[0]};
endmodule
//@ io_cat_bytes_wide - clk=2
module io_cat_bytes_wide(input clk, input we, input [1:0] a, input [7:0] d, input [95:0] k, output logic [95:0] q, r);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[20 +: 32] <= {m[0], m[1], m[2], m[3]}; r <= {k[50:0], m[0], m[1], m[2], m[3], k[12:0]}; end
endmodule
//@ io_loop_sum - clk=2
module io_loop_sum(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin automatic logic [31:0] t = 0; if (we) m[a] <= d; for (int i = 0; i < 4; i++) t = t - m[i]; q <= t >> 2; end
endmodule
//@ io_checksum - clk=2
module io_checksum(input clk, input we, input [2:0] a, input [15:0] d, output logic [15:0] q);
  logic [15:0] m [0:7]; logic [31:0] t; always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin t = 0; for (int i = 0; i < 8; i++) t = t + m[i]; t = (t >> 16) + (t & 32'hffff); q = ~t[15:0]; end
endmodule
//@ io_abs_diff - clk=2
module io_abs_diff(input clk, input we, input a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] t = m[0] - m[1]; assign q = t[31] ? -t : t;
endmodule
//@ io_average - clk=2
module io_average(input clk, input we, input a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = m[0] + ((m[1] - m[0]) >> 1);
endmodule
//@ io_average_cut - clk=2
module io_average_cut(input clk, input we, input a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = m[0] + ((m[1] - m[0]) >> 1);
endmodule
