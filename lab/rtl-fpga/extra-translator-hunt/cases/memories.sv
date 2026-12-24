//@ m_wfirst - clk=2
module m_wfirst(input clk, input we, input [3:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:15]; always_ff @(posedge clk) begin if (we) begin m[a] <= d; q <= d; end else q <= m[a]; end endmodule
//@ m_block_wfirst - clk=2
module m_block_wfirst(input clk, input we, input [3:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:15]; always @(posedge clk) begin if (we) m[a] = d; q = m[a]; end endmodule
//@ m_addr_reg - clk=2
module m_addr_reg(input clk, input we, input [3:0] a, input [7:0] d, output [7:0] q); logic [7:0] m [0:15]; logic [3:0] r; always_ff @(posedge clk) begin if (we) m[a] <= d; r <= a; end assign q = m[r]; endmodule
//@ m_big - clk=2
module m_big(input clk, input we, input [11:0] a, input [31:0] d, output logic [31:0] q); logic [31:0] m [0:4095]; always_ff @(posedge clk) begin if (we) m[{8'b0, a[3:0]}] <= d; q <= m[{8'b0, a[7:4]}]; end endmodule
//@ m_big_npo2 - clk=2
module m_big_npo2(input clk, input we, input [11:0] a, input [31:0] d, output logic [31:0] q); logic [31:0] m [0:2999]; always_ff @(posedge clk) begin if (we) m[a ^ 12'hbb0] <= d; q <= m[a ^ 12'hbb4]; end endmodule
//@ m_be - clk=2
module m_be(input clk, input [3:0] be, input [3:0] a, input [31:0] d, output logic [31:0] q); logic [31:0] m [0:15]; always_ff @(posedge clk) begin if (be[0]) m[a][7:0] <= d[7:0]; if (be[1]) m[a][15:8] <= d[15:8]; if (be[2]) m[a][23:16] <= d[23:16]; if (be[3]) m[a][31:24] <= d[31:24]; q <= m[a]; end endmodule
//@ m_be_big - clk=2
module m_be_big(input clk, input [3:0] be, input [11:0] a, input [31:0] d, output logic [31:0] q); logic [3:0][7:0] m [0:4095]; always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) if (be[i]) m[a & 12'h803][i] <= d[8*i +: 8]; q <= m[a & 12'h803]; end endmodule
//@ m_two_wr_same - clk=2
module m_two_wr_same(input clk, input wa, wb, input [2:0] a, b, input [7:0] d, e, output [7:0] q); logic [7:0] m [0:7]; always_ff @(posedge clk) begin if (wa) m[a] <= d; if (wb) m[b] <= e; end assign q = m[a]; endmodule
//@ m_fifo rst_n clk=2
module m_fifo(input clk, rst_n, input push, pop, input [7:0] d, output [7:0] q, output full, empty, output logic [2:0] cnt); logic [7:0] m [0:4]; logic [2:0] w, r; assign full = cnt == 5; assign empty = cnt == 0; assign q = m[r]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; cnt <= 0; end else begin if (push && !full) begin m[w] <= d; w <= w == 4 ? 0 : w + 1; end if (pop && !empty) r <= r == 4 ? 0 : r + 1; cnt <= cnt + 3'(push && !full) - 3'(pop && !empty); end endmodule
//@ m_shift - clk=2
module m_shift(input clk, input [7:0] d, input [2:0] i, output [7:0] q); logic [7:0] m [0:7]; always_ff @(posedge clk) begin for (int k = 1; k < 8; k++) m[k] <= m[k-1]; m[0] <= d; end assign q = m[i]; endmodule
//@ m_rmw_two - clk=2
module m_rmw_two(input clk, input [3:0] a, b, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:15]; always_ff @(posedge clk) begin m[a] <= m[b] + d; m[b] <= m[a]; q <= m[a] ^ m[b]; end endmodule
//@ m_oob_big - clk=2
module m_oob_big(input clk, input we, input [2:0] a, b, input [15:0] d, output logic [15:0] q); logic [15:0] m [0:4499]; always_ff @(posedge clk) begin if (we) m[13'd4496 + a] <= d; q <= m[13'd4496 + b]; end endmodule
//@ m_wide_word - clk=2
module m_wide_word(input clk, input we, input [2:0] a, b, input [127:0] d, input [3:0] s, output [7:0] q, output logic [127:0] r); logic [127:0] m [0:7]; always_ff @(posedge clk) begin if (we) m[a] <= d; r <= m[b]; end assign q = m[b][8*s +: 8]; endmodule
//@ m_1bit - clk=2
module m_1bit(input clk, input we, input [4:0] a, b, input d, output logic q, output o); logic m [0:31]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[b]; end assign o = m[a] ^ m[b]; endmodule
//@ m_signed - clk=2
module m_signed(input clk, input we, input [1:0] a, b, input signed [7:0] d, output signed [15:0] q, output lt, output [15:0] s); logic signed [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d; assign q = m[a] * m[b]; assign lt = m[a] < m[b]; assign s = m[a] >>> 2; endmodule
//@ m_addr_glitch - clk=2
module m_addr_glitch(input clk, input [2:0] a, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:7]; logic [2:0] p; always_ff @(posedge clk) begin p = a + 1; m[p] <= d; p = p ^ 3'd5; q <= m[p]; p = 0; end endmodule
//@ m_init_file_like - clk=2
module m_init_file_like(input clk, input [3:0] a, input we, input [7:0] d, output logic [7:0] q); logic [7:0] m [0:15]; integer i; initial begin for (i = 0; i < 16; i = i + 1) m[i] = i * 17; m[3] = 8'haa; m[4][3:0] = 4'h1; end always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
//@ m_cond_index - clk=2
module m_cond_index(input clk, input s, input [2:0] a, b, input [7:0] d, output [7:0] q); logic [7:0] m [0:7]; always_ff @(posedge clk) m[s ? a : b] <= s ? d : ~d; assign q = m[s ? b : a]; endmodule
//@ m_five_ports - clk=2
module m_five_ports(input clk, input [4:0] we, input [2:0] a, input [7:0] d, output [7:0] q); logic [7:0] m [0:7]; always_ff @(posedge clk) begin for (int i = 0; i < 5; i++) if (we[i]) m[a + 3'(i * i)] <= d + 8'(i); end assign q = m[a]; endmodule
