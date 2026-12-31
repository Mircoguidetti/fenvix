// requantise: 32 bit accumulators, multiply by 16 bits, shift with rounding half away from zero, zero point, clamp; activation from a table
module e03 #(parameter L=SIZE)(input logic clk, input logic v, input logic signed [L-1:0][31:0] acc, input logic [15:0] mul, input logic [4:0] sh, input logic signed [7:0] zp, input logic [1:0] act, output logic signed [L-1:0][7:0] y, output logic vo);
  function automatic logic signed [7:0] lut(input logic signed [7:0] x); unique casez (x) 8'b0???????: lut = x; 8'b1111????: lut = x >>> 2; 8'b1110????: lut = -8'sd3; default: lut = -8'sd4; endcase endfunction
  logic signed [48:0] p [L]; logic v1, v2; logic signed [L-1:0][33:0] r;
  always_ff @(posedge clk) begin v1 <= v; v2 <= v1; vo <= v2;
    for (int i = 0; i < L; i++) begin automatic logic signed [48:0] t; automatic logic signed [33:0] z; automatic logic signed [7:0] c; p[i] <= $signed(acc[i]) * $signed({1'b0, mul}); t = p[i]; if (sh != 0) t = (t + (49'sd1 <<< (sh - 1)) - 49'(t < 0)) >>> sh; r[i] <= 34'(t >>> 15);
      z = $signed(r[i]) + zp; c = z > 127 ? 8'sd127 : z < -128 ? -8'sd128 : 8'(z); case (act) 2'd1: c = c < 0 ? 8'sd0 : c; 2'd2: c = lut(c); 2'd3: c = c > 6 ? 8'sd6 : c < 0 ? '0 : c; default: ; endcase y[i] <= c; end end
endmodule
