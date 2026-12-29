module mem_16x32(input [3:0] R0_addr, input R0_en, R0_clk, output [31:0] R0_data, input [3:0] W0_addr, input W0_en, W0_clk, input [31:0] W0_data, input [3:0] W0_mask);
  reg [31:0] Memory[0:15]; reg _R0_en_d0; reg [3:0] _R0_addr_d0;
  always @(posedge R0_clk) begin _R0_en_d0 <= R0_en; _R0_addr_d0 <= R0_addr; end
  always @(posedge W0_clk) begin if (W0_en & W0_mask[0]) Memory[W0_addr][32'h0 +: 8] <= W0_data[7:0]; if (W0_en & W0_mask[1]) Memory[W0_addr][32'h8 +: 8] <= W0_data[15:8]; if (W0_en & W0_mask[2]) Memory[W0_addr][32'h10 +: 8] <= W0_data[23:16]; if (W0_en & W0_mask[3]) Memory[W0_addr][32'h18 +: 8] <= W0_data[31:24]; end
  assign R0_data = _R0_en_d0 ? Memory[_R0_addr_d0] : 32'bx;
endmodule
module firtool(input clk, reset, input io_in_valid, output io_in_ready, input [3:0] io_in_bits_op, input [31:0] io_in_bits_a, io_in_bits_b, input [3:0] io_mask, input io_out_ready, output io_out_valid, output [31:0] io_out_bits, io_m, output [7:0] io_max);
  reg [31:0] a, b; reg [3:0] op; reg busy; wire _io_in_ready_T = ~busy | io_out_ready; wire _GEN = _io_in_ready_T & io_in_valid;
  wire [15:0][31:0] _GEN_0 = {{a}, {b}, {a ^ b}, {a | b}, {a & b}, {{31'h0, $signed(a) < $signed(b)}}, {{31'h0, a < b}}, {a >> b[4:0]}, {$signed($signed(a) >>> b[4:0])}, {a << b[4:0]}, {a - b}, {a + b}, {32'(a[15:0] * b[15:0])}, {32'h0}, {~a}, {-b}};
  always @(posedge clk) begin if (reset) begin busy <= 1'h0; op <= 4'h0; end else begin busy <= _GEN | ~io_out_ready & busy; if (_GEN) op <= io_in_bits_op; end if (_GEN) begin a <= io_in_bits_a; b <= io_in_bits_b; end end
  mem_16x32 mem_ext (.R0_addr(io_in_bits_op), .R0_en(1'h1), .R0_clk(clk), .R0_data(io_m), .W0_addr(op), .W0_en(busy), .W0_clk(clk), .W0_data(_GEN_0[op]), .W0_mask(io_mask));
  wire [7:0] m1 = a[7:0] > a[15:8] ? a[7:0] : a[15:8]; wire [7:0] m2 = a[23:16] > a[31:24] ? a[23:16] : a[31:24];
  reg [7:0] mx; always @(posedge clk) begin automatic logic _T = m1 > m2; if (reset) mx <= 8'h0; else if (_T) mx <= m1; else mx <= m2; end
  assign io_in_ready = _io_in_ready_T; assign io_out_valid = busy; assign io_out_bits = _GEN_0[op]; assign io_max = mx;
endmodule
