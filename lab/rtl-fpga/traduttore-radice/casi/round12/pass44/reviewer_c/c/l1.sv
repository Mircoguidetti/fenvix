// Verilog-95/2001 for Icarus too: accumulator bank with signed parts, rounding, table by initial, indexed part selects in ascending vectors, shifts, nested functions
module l1 (clk, rst, a, b, sh, md, wa, ra, we, q, r, s, t, fl); input clk, rst, we; input signed [15:0] a, b; input [4:0] sh; input [2:0] md; input [3:0] wa, ra; output reg signed [31:0] q; output reg [15:0] r; output signed [15:0] s; output reg [0:31] t; output reg [3:0] fl;
  reg signed [31:0] acc [0:15]; reg [7:0] tb [0:15]; integer i; initial begin for (i = 0; i < 16; i = i + 1) begin tb[i] = (i * i * 3) >> 2; acc[i] = 0; end t = 0; end
  wire signed [31:0] p = a * b; wire signed [31:0] rd = acc[ra];
  function signed [31:0] rnd; input signed [31:0] x; input [4:0] n; input [2:0] m; reg signed [31:0] f, h; reg g, st; begin f = x >>> n; h = x - (f <<< n); g = n != 0 && x[n-1]; st = n > 1 && ((h & ((32'd1 << (n - 1)) - 1)) != 0);
    case (m) 3'd0: rnd = f; 3'd1: rnd = f + (g & (st | f[0])); 3'd2: rnd = f + g; 3'd3: rnd = f + (n != 0 && h != 0); 3'd4: rnd = x < 0 ? f + (n != 0 && h != 0) : f; 3'd5: rnd = f | (n != 0 && h != 0); default: rnd = x / (32'sd1 <<< (n > 30 ? 30 : n)); endcase end endfunction
  function signed [15:0] st16; input signed [31:0] x; st16 = x > 32767 ? 16'sd32767 : x < -32768 ? -16'sd32768 : x[15:0]; endfunction
  assign s = st16(rnd(rd, sh, md));
  always @(posedge clk) begin if (we) acc[wa] <= md[2] ? p : acc[wa] + p; q <= rnd(p, sh, md); r <= {tb[a[3:0]], tb[~a[7:4]]} + {{8{b[15]}}, tb[ra]}; if (we) t[{wa[2:0], 2'b00} +: 4] <= a[7 -: 4] ^ t[{ra[2:0], 2'b01} +: 3];
    if (rst) begin fl <= 0; t <= 32'h0; end else fl <= {p < 0, p == 0, $signed(p[31:16]) > a, ^p} | (fl & {4{~we}}); end
endmodule
