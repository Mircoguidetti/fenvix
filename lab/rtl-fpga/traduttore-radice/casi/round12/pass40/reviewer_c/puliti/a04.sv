// softmax: exp table with linear interpolation, running max, reciprocal by iteration
module a04 (input logic clk, rst_n, input logic start, input logic signed [15:0] x, input logic xv, xl, output logic [15:0] y, output logic yv, output logic [7:0] idx_max);
  logic [15:0] lut [0:32]; logic [15:0] slope [0:31];
  initial begin for (int i=0;i<=32;i++) lut[i] = 16'(65535 / (1 + i*i/3 + i)); for (int i=0;i<32;i++) slope[i] = lut[i] - lut[i+1]; end
  logic signed [15:0] mx, sb_[16]; logic [3:0] n, k; logic [7:0] pos; logic signed [16:0] dlt; logic [20:0] sum; typedef enum logic [2:0] {IDLE, LOAD, EXP, NORM, OUT} st_e; st_e s;
  logic [15:0] ex [16]; logic [15:0] base; logic [31:0] ip; logic [4:0] seg; logic [36:0] num; logic [5:0] it; logic [15:0] quo; logic [21:0] rem;
  assign dlt = mx - sb_[k]; assign seg = (dlt[16:11] != 0) ? 5'd31 : dlt[10:6]; assign ip = slope[seg] * dlt[5:0]; assign base = (|dlt[16:11]) ? 16'd0 : lut[seg] - ip[21:6];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin s <= IDLE; n <= 0; k <= 0; mx <= 16'sh8000; sum <= 0; pos <= 0; idx_max <= '1; yv <= 0; y <= 0; it <= 0; quo <= 0; rem <= 0; end
    else begin yv <= 1'b0;
      case (s)
        IDLE: if (start) begin s <= LOAD; n <= 0; mx <= 16'sh8000; sum <= '0; pos <= '0; end
        LOAD: if (xv) begin sb_[n] <= x; pos <= pos + 1; if (x > mx) begin mx <= x; idx_max <= pos; end if (xl || n == 4'hf) begin s <= EXP; k <= 0; end else n <= n + 1; end
        EXP: begin ex[k] <= base; sum <= sum + base; if (k == n) begin s <= NORM; k <= 0; it <= 0; rem <= 0; end else k <= k + 1; end
        NORM: begin logic [21:0] t; t = {rem[20:0], it < 16 ? ex[k][4'(15-it)] : 1'b0}; if (t >= {1'b0,sum}) begin rem <= t - {1'b0,sum}; quo <= {quo[14:0],1'b1}; end else begin rem <= t; quo <= {quo[14:0],1'b0}; end
          if (it == 6'd31) s <= OUT; it <= it + 1; end
        OUT: begin y <= quo; yv <= 1; rem <= 0; it <= 0; quo <= 0; if (k == n) s <= IDLE; else begin k <= k + 1; s <= NORM; end end
        default: s <= IDLE;
      endcase end
  end
endmodule
