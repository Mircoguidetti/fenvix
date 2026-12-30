// quant param unpack, per-tensor zero points, int4 packing/unpacking, GeLU table symmetrical, dynamic range controller, saturating counters, shadow regs with parity, time-multiplexed mult, multi-cycle path enable
module s2 (input logic clk, rst_n, input logic start, input logic [63:0] vec, input logic i4, zpen, input logic signed [7:0] zp, input logic [2:0] tsel, output logic signed [31:0] dot, output logic dv, output logic [7:0] gelu, input logic signed [7:0] gx, output logic [3:0] exp_, output logic perr, input logic flip, input logic wr, input logic [1:0] wa, input logic [7:0] wd, output logic [31:0] pk4);
  localparam logic [7:0] G [16] = '{8'd0, 8'd1, 8'd3, 8'd6, 8'd10, 8'd15, 8'd21, 8'd28, 8'd36, 8'd45, 8'd54, 8'd64, 8'd74, 8'd85, 8'd96, 8'd107};
  logic [3:0] ph; logic [63:0] vq; logic run; logic signed [7:0] wt [16]; initial for (int i = 0; i < 16; i++) wt[i] = 8'(i * 17 - 100);
  logic signed [8:0] op; logic signed [16:0] p; logic pv, pl; logic signed [31:0] acc;
  always_comb if (i4) op = 9'(signed'(vq[ph*4 +: 4])); else op = 9'(signed'(vq[ph[2:0]*8 +: 8])); 
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin run <= 0; ph <= 0; vq <= 0; pv <= 0; pl <= 0; p <= 0; acc <= 0; dot <= 0; dv <= 0; end else begin if (start && !run) begin run <= 1; ph <= 0; vq <= vec; end else if (run) begin ph <= ph + 1; if (ph == (i4 ? 4'd15 : 4'd7)) run <= 0; end
    pv <= run; pl <= run && ph == (i4 ? 15 : 7); p <= (zpen ? op - 9'(zp) : op) * wt[ph]; dv <= pl; if (pl) begin dot <= acc + p; acc <= 0; end else if (pv) acc <= acc + p; end
  always_ff @(posedge clk) if (wr) wt[{tsel[1:0], wa}] <= $signed(wd);
  logic [7:0] ag; assign ag = gx[7] ? 8'(-gx) : gx; logic [8:0] itp; assign itp = ({1'b0, G[ag[6:3]]} * (4'd8 - ag[2:0]) + (ag[6:3] == 15 ? 9'd118 : {1'b0, G[ag[6:3] + 4'd1]}) * ag[2:0]) >> 3; assign gelu = gx == -8'sd128 ? 8'd0 : gx < 0 ? 8'(9'd0 + itp - ag) : itp[7:0];
  logic [31:0] mx; assign mx = dot < 0 ? ~dot : dot; always_comb begin exp_ = 4'd0; for (int i = 0; i < 15; i++) if (mx >> (i + 8) != 0) exp_ = 4'(i + 1); end
  logic [1:0][8:0] sh; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sh <= {2{9'h100}}; perr <= 0; end else begin if (wr) sh[wa[0]] <= {~^wd, wd}; if (flip) sh[wa[0]][wa[1] ? 3 : 7] ^= 1'b1; perr <= ~^sh[0] | ~^sh[1]; end
  always_comb for (int i = 0; i < 8; i++) begin logic signed [7:0] b; logic signed [8:0] r; b = vec[8*i +: 8]; r = (b + 9'sd8) >>> 4; pk4[4*i +: 4] = r > 7 ? 4'd7 : r[3:0]; end
endmodule
