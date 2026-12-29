module mem_16x32(input [3:0] R0_addr, input R0_en, R0_clk, output [31:0] R0_data, input [3:0] W0_addr, input W0_en, W0_clk, input [31:0] W0_data, input [3:0] W0_mask);
  reg [31:0] Memory[0:15]; reg _R0_en_d0; reg [3:0] _R0_addr_d0;
  always @(posedge R0_clk) begin _R0_en_d0 <= R0_en; _R0_addr_d0 <= R0_addr; end
  always @(posedge W0_clk) begin if (W0_en & W0_mask[0]) Memory[W0_addr][32'h0 +: 8] <= W0_data[7:0]; if (W0_en & W0_mask[1]) Memory[W0_addr][32'h8 +: 8] <= W0_data[15:8]; if (W0_en & W0_mask[2]) Memory[W0_addr][32'h10 +: 8] <= W0_data[23:16]; if (W0_en & W0_mask[3]) Memory[W0_addr][32'h18 +: 8] <= ~W0_data[31:24]; end
  `ifdef ENABLE_INITIAL_MEM_
    reg [31:0] _RANDOM_MEM; initial begin `INIT_RANDOM_PROLOG_ end
  `endif
  assign R0_data = _R0_en_d0 ? Memory[_R0_addr_d0] : 32'bx;
endmodule
module t(input clock, reset, input io_w, input [3:0] io_wa, input [31:0] io_wd, input [3:0] io_wm, input io_r, input [3:0] io_ra, output [31:0] io_q, input [2:0] io_sel, input [7:0] io_a, output [7:0] io_o, output reg [31:0] acc);
  wire [31:0] _m_R0_data; reg [2:0] st; reg [7:0] c_0, c_1, c_2;
  wire [7:0][7:0] _GEN = {{c_2}, {c_2 ^ 8'h1}, {io_a}, {c_0 + c_1}, {8'h0}, {c_2}, {c_1}, {c_0}};
  wire _GEN_0 = st == 3'h2 & io_w;
  always @(posedge clock) begin
    automatic logic [7:0] _t; automatic logic _x = |st; _t = c_0 + io_a;
    if (reset) begin st <= 3'h0; acc <= 32'h0; end
    else begin casez (st) 3'b000: if (io_r) st <= 3'h1; 3'b001: st <= {1'h1, io_w, 1'h0}; 3'b1?0: st <= 3'h2; default: st <= _GEN_0 ? 3'h0 : st + 3'h1; endcase
      if (_x) acc <= acc + (_m_R0_data === 32'hx ? 32'h0 : _m_R0_data); end
    if (_x & ~_GEN_0) begin c_0 <= _t; c_1 <= c_0; end else if (io_sel[0]) c_2 <= _GEN[st];
  end
  mem_16x32 m(.R0_addr(io_ra), .R0_en(io_r), .R0_clk(clock), .R0_data(_m_R0_data), .W0_addr(io_wa), .W0_en(io_w), .W0_clk(clock), .W0_data(io_wd), .W0_mask(io_wm));
  assign io_q = _m_R0_data; assign io_o = _GEN[io_sel];
endmodule
