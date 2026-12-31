package sa_pkg;
  parameter int DW = 8, AW = 32;
  typedef enum logic [1:0] {IDLE, LOADW, RUN, DRAIN} mode_e;
  typedef struct packed { logic vld; logic last; logic signed [DW-1:0] d; } act_t;
  typedef struct packed { logic vld; logic signed [AW-1:0] s; } psum_t;
  function automatic logic signed [AW-1:0] sat_add(input logic signed [AW-1:0] a, input logic signed [AW-1:0] b);
    logic signed [AW:0] t; t = a + b;
    if (t > $signed({2'b00, {(AW-1){1'b1}}})) return {1'b0, {(AW-1){1'b1}}};
    if (t < $signed({2'b11, {(AW-1){1'b0}}})) return {1'b1, {(AW-1){1'b0}}};
    return t[AW-1:0];
  endfunction
endpackage
module pe import sa_pkg::*; (input logic clk, rst_n, input mode_e mode, input logic wsel, input logic wen, input logic signed [DW-1:0] win, output logic signed [DW-1:0] wout,
  input act_t ain, output act_t aout, input psum_t pin, output psum_t pout);
  logic signed [DW-1:0] w [2]; logic signed [2*DW-1:0] prod;
  assign prod = ain.d * w[wsel];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin w[0] <= '0; w[1] <= '0; aout <= '0; pout <= '0; end
    else begin
      if (wen) w[~wsel] <= win;
      aout <= ain;
      if (mode inside {RUN, DRAIN}) begin
        pout.vld <= pin.vld & ain.vld;
        if (ain.vld) pout.s <= sat_add(pin.s, AW'(prod)); else pout.s <= pin.s;
      end
    end
  end
  assign wout = w[~wsel];
endmodule
module t import sa_pkg::*; #(parameter R = 32, C = 32) (input logic clk, rst_n, input mode_e mode, input logic wsel, wen, input logic signed [C-1:0][DW-1:0] w_i, input act_t [R-1:0] a_i, output psum_t [C-1:0] p_o, output logic [R-1:0] last_o);
  act_t a [R][C+1]; psum_t p [R+1][C]; logic signed [DW-1:0] w [R+1][C];
  for (genvar r = 0; r < R; r++) begin : g_skew
    act_t sk [r+1];
    if (r == 0) assign sk[0] = a_i[0];
    else always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i <= r; i++) sk[i] <= '0; else begin sk[0] <= a_i[r]; for (int i = 1; i <= r; i++) sk[i] <= sk[i-1]; end
    assign a[r][0] = sk[r]; assign last_o[r] = a[r][C].last & a[r][C].vld;
  end
  for (genvar c = 0; c < C; c++) begin : g_top assign w[0][c] = w_i[c]; assign p[0][c] = '{vld: 1'b1, s: '0}; assign p_o[c] = p[R][c]; end
  for (genvar r = 0; r < R; r++) begin : g_r for (genvar c = 0; c < C; c++) begin : g_c
    pe u_pe (.clk, .rst_n, .mode, .wsel, .wen, .win(w[r][c]), .wout(w[r+1][c]), .ain(a[r][c]), .aout(a[r][c+1]), .pin(p[r][c]), .pout(p[r+1][c]));
  end end
endmodule
