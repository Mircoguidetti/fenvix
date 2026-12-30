// tensor core: line buffer (packed wide), window extractor, 3x3 conv with adder tree in functions, requant per channel table, pooling
`define CLOG2(x) ((x) <= 1 ? 1 : $clog2(x))
module linebuf #(parameter int W = 8, LEN = 16, ROWS = 3) (input logic clk, rst_n, we, input logic [W-1:0] d, input logic [`CLOG2(LEN)-1:0] rx, output logic [ROWS-1:0][2:0][W-1:0] win, output logic [`CLOG2(ROWS+1)-1:0] top);
  logic [ROWS:0][LEN-1:0][W-1:0] buf_q; logic [`CLOG2(LEN)-1:0] wx; logic [`CLOG2(ROWS+1)-1:0] wr;
  always_ff @(posedge clk or negedge rst_n) begin : wr_p
    if (!rst_n) begin wx <= '0; wr <= '0; buf_q <= '0; end
    else if (we) begin buf_q[wr][wx] <= d; wx <= wx + 1'b1; if (&wx) wr <= wr == ROWS ? '0 : wr + 1'b1; end end
  assign top = (wr == ROWS) ? '0 : wr + 1'b1;
  always_comb for (int r = 0; r < ROWS; r++) begin automatic int rr; rr = int'(top) + r; if (rr > ROWS) rr -= ROWS + 1;
    for (int k = 0; k < 3; k++) win[r][k] = (int'(rx) + k - 1 < 0 || int'(rx) + k - 1 >= LEN) ? '0 : buf_q[rr][int'(rx) + k - 1]; end
endmodule
module c1 #(parameter int CH = 4, LEN = 16) (input logic clk, rst_n, we, input logic [7:0] pix, input logic [`CLOG2(LEN)-1:0] rx, input logic cfg_we, input logic [5:0] cfg_a, input logic [15:0] cfg_d, input logic vin, output logic [CH-1:0][7:0] y, output logic vout, output logic [7:0] pool, output logic [1:0] top);
  logic signed [7:0] coef [CH][3][3]; logic [15:0] mult [CH]; logic [4:0] shf [CH]; logic signed [15:0] bias [CH];
  logic [2:0][2:0][7:0] win; logic v1, v2, v3;
  linebuf #(.LEN(LEN)) u_lb (.clk, .rst_n, .we, .d(pix), .rx, .win, .top);
  always_ff @(posedge clk) if (cfg_we) unique casez (cfg_a)
      6'b00????: if (cfg_a[3:0] < 9) for (int c = 0; c < CH; c++) if (cfg_d[8+c]) coef[c][cfg_a[3:0]/3][cfg_a[3:0]%3] <= cfg_d[7:0];
      6'b0100??: mult[cfg_a[1:0]] <= cfg_d;
      6'b0101??: shf[cfg_a[1:0]] <= cfg_d[4:0];
      6'b0110??: bias[cfg_a[1:0]] <= cfg_d;
      default: ; endcase
  function automatic logic signed [19:0] tree(input logic signed [8:0][15:0] p); logic signed [19:0] l [5]; 
    for (int i = 0; i < 4; i++) l[i] = 20'($signed(p[2*i])) + 20'($signed(p[2*i+1])); l[4] = 20'($signed(p[8]));
    return (l[0] + l[1]) + (l[2] + l[3]) + l[4]; endfunction
  for (genvar c = 0; c < CH; c++) begin : g_ch
    logic signed [8:0][15:0] pr; logic signed [19:0] s; logic signed [36:0] m; logic signed [36:0] rnd;
    always_ff @(posedge clk) begin
      for (int r = 0; r < 3; r++) for (int k = 0; k < 3; k++) pr[r*3+k] <= 16'(coef[c][r][k] * $signed({1'b0, win[r][k]}));
      s <= tree(pr) + 20'(bias[c]);
      m <= s * $signed({1'b0, mult[c]}); end
    assign rnd = shf[c] == 0 ? '0 : 37'sd1 <<< (shf[c] - 5'd1);
    logic signed [36:0] t; assign t = (m + rnd - 37'(m[36] && shf[c] != 0)) >>> shf[c];
    always_comb if (t > 255) y[c] = 8'd255; else if (t < 0) y[c] = 8'd0; else y[c] = t[7:0];
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {v1, v2, v3} <= '0; else {v3, v2, v1} <= {v2, v1, vin}; assign vout = v3;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pool <= '0; else if (vout) begin logic [7:0] mx; mx = 0; foreach (y[i]) if (y[i] > mx) mx = y[i]; pool <= mx; end
endmodule
