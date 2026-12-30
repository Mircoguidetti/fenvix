// piecewise-linear activation: gelu/sigmoid/tanh with ROM tables, plus requantisation
module pwl_act #(parameter LANES = 64, parameter W = 16, parameter SEG = 16) (
  input  wire                   clk, input wire rst,
  input  wire                   in_vld, output wire in_rdy,
  input  wire [1:0]             mode,
  input  wire signed [LANES*W-1:0] x,
  output reg                    out_vld, input wire out_rdy,
  output reg  [LANES*8-1:0]     y
);
  localparam SB = $clog2(SEG);
  localparam logic signed [15:0] SLOPE [0:1][0:SEG-1] = '{
    '{16'sd12, 16'sd55, 16'sd200, 16'sd580, 16'sd1290, 16'sd2204, 16'sd3000, 16'sd4096,
      16'sd4096, 16'sd3000, 16'sd2204, 16'sd1290, 16'sd580, 16'sd200, 16'sd55, 16'sd12},
    '{-16'sd1, -16'sd15, -16'sd120, -16'sd400, -16'sd600, -16'sd90, 16'sd1000, 16'sd3100,
      16'sd5000, 16'sd7190, 16'sd8280, 16'sd8790, 16'sd8590, 16'sd8300, 16'sd8207, 16'sd8193}};
  logic signed [23:0] OFFS [0:1][0:SEG-1];
  initial begin
    for (int f = 0; f < 2; f++)
      for (int i = 0; i < SEG; i++)
        OFFS[f][i] = f ? 24'(i*i*37 - 512) : 24'($signed(i - 8) * 1024);
  end
  reg s1_v; reg [1:0] s1_mode;
  reg signed [W-1:0] s1_x [0:LANES-1];
  reg signed [W+17:0] s2_p [0:LANES-1];
  reg s2_v; reg [1:0] s2_mode;
  wire adv = !out_vld || out_rdy;
  assign in_rdy = adv;

  function [7:0] sat8;
    input signed [W+17:0] v;
    reg signed [W+17:0] r;
    begin
      r = (v + (1 <<< 11)) >>> 12;
      if (r > 127) sat8 = 8'h7f;
      else if (r < -128) sat8 = 8'h80;
      else sat8 = r[7:0];
    end
  endfunction

  integer i;
  always @(posedge clk) begin
    if (rst) begin
      s1_v <= 0; s2_v <= 0; out_vld <= 0; s1_mode <= 0; s2_mode <= 0;
    end else if (adv) begin
      s1_v <= in_vld; s1_mode <= mode;
      s2_v <= s1_v;   s2_mode <= s1_mode;
      out_vld <= s2_v;
      for (i = 0; i < LANES; i = i + 1) begin
        s1_x[i] <= x[i*W +: W];
        case (s1_mode)
          2'd0: s2_p[i] <= s1_x[i] * SLOPE[0][s1_x[i][W-1 -: SB] ^ (1 << (SB-1))] + OFFS[0][s1_x[i][W-1 -: SB] ^ (1 << (SB-1))];
          2'd1: s2_p[i] <= s1_x[i] * SLOPE[1][s1_x[i][W-1 -: SB] ^ 4'd8] + OFFS[1][s1_x[i][W-1 -: SB] ^ 4'd8];
          2'd2: s2_p[i] <= s1_x[i][W-1] ? 0 : s1_x[i] <<< 4;
          default: s2_p[i] <= s1_x[i];
        endcase
        y[i*8 +: 8] <= sat8(s2_p[i]);
      end
    end
  end
endmodule
