module t #(parameter HA = 640, HF = 16, HS = 96, HB = 48, VA = 480, VF = 10, VS = 2, VB = 33)(input clk, rst, ce, input [9:0] sx, sy, input [23:0] c, output logic hs, vs, de, output logic [23:0] rgb, output logic [18:0] adr, output logic [9:0] x, y);
  localparam HT = HA+HF+HS+HB, VT = VA+VF+VS+VB; wire eol = x == HT-1; wire eof = eol && y == VT-1;
  always_ff @(posedge clk) if (rst) begin x <= 0; y <= 0; adr <= 0; end else if (ce) begin x <= eol ? 0 : x + 1; if (eol) y <= y == VT-1 ? 0 : y + 1; if (eof) adr <= 0; else if (x < HA && y < VA) adr <= adr + 1; end
  always_comb begin de = x < HA && y < VA; hs = !(x >= HA+HF && x < HA+HF+HS); vs = !(y inside {[VA+VF:VA+VF+VS-1]}); end
  wire signed [10:0] dx = $signed({1'b0, x}) - $signed({1'b0, sx}), dy = $signed({1'b0, y}) - $signed({1'b0, sy}); wire in = dx >= 0 && dx < 16 && dy >= 0 && dy < 16;
  always_ff @(posedge clk) rgb <= !de ? 0 : in && ((dx[3:0] ^ dy[3:0]) & 4'd9) != 0 ? c : {x[7:0], y[7:0], x[9:2] + y[9:2]};
endmodule
