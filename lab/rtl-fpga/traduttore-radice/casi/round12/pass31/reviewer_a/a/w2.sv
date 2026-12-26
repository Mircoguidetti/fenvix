module t(input clk, rst, input signed [15:0] xr, xi, wr, wi, input [2:0] sh, input en, output logic signed [16:0] yr, yi, output logic [4:0] st, output logic signed [7:0] sat);
  logic signed [31:0] a, b, c, d; logic signed [32:0] sr, si; logic [4:0] v;
  task automatic rnd(input logic signed [32:0] i, input logic [2:0] s, output logic signed [16:0] o); logic signed [32:0] t; t = i + (33'sd1 <<< (14 + s)); o = 17'(t >>> (15 + s)); endtask
  function automatic logic signed [7:0] clip(input logic signed [16:0] x); if (x > 127) return 8'sd127; else if (x < -128) return -8'sd128; return x[7:0]; endfunction
  always_ff @(posedge clk) begin v <= {v[3:0], en}; if (rst) v <= '0; if (en) begin a <= xr * wr; b <= xi * wi; c <= xr * wi; d <= xi * wr; end
   if (v[0]) begin sr <= a - b; si <= c + d; end if (v[1]) begin rnd(sr, sh, yr); rnd(si, sh, yi); end sat <= clip(yr >>> 3) - clip(yi); end
  assign st = v;
endmodule
