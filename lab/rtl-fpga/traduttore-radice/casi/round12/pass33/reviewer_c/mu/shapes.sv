typedef struct packed { logic [7:0] len; logic signed [7:0] off; logic [15:0] tag; } hdr;
module t(input clk, input [15:0] a, b, input signed [15:0] s, input hdr h, input [79:0] w, output logic [31:0] y);
  logic [15:0] m [0:15]; logic [11:0] cnt; logic [2:0] st;
  always_ff @(posedge clk) begin m[a[3:0]] <= b; if (a[0]) cnt <= cnt == 12'd2500 ? 0 : cnt + 1; if (cnt == 12'd2500 && st == 3'd5 && b[2]) st <= 0; else if (a[1]) st <= st + 1; end
  function automatic logic near(input logic [15:0] p, q); return (p > q ? p - q : q - p) <= 16'd12; endfunction
  always_comb begin
    y[0] = a + b + {8'd0, h.len} < 16'd1000; y[1] = a - b == 16'd77; y[2] = {a[7:0], b[7:0]} == 16'hbeef; y[3] = a[7:0] * b[7:0] == 16'd3000;
    y[4] = (a ^ b) == 16'h1234; y[5] = (a & 16'h0ff0) == 16'h0550; y[6] = near(a, b); y[7] = h.off < -8'sd100; y[8] = s >= -16'sd3000 && s < 16'sd3000;
    y[9] = (a >> b[3:0]) == 16'd9; y[10] = m[b[3:0]] == 16'd4321; y[11] = a % 16'd1000 == 16'd999; y[12] = a == ~b; y[13] = w[70:7] == 64'h0123_4567_89ab_cdef;
    y[14] = w > 80'h8000_0000_0000_0000_0001; y[15] = a inside {[16'd100:16'd200], 16'd300}; y[16] = $countones(a) > 13; y[17] = {h.tag, h.len} >= 24'habcd12;
    y[18] = a == b + 16'd1; y[19] = m[a[3:0]] > m[b[3:0]]; y[20] = (a < b ? a : b) > 16'd50000; y[21] = $signed({1'b0, a}) - $signed({1'b0, b}) < -17'sd40000;
    y[22] = a[15:8] == h.len && b[7:0] == h.tag[7:0]; y[23] = (a / 16'd100) == 16'd42; y[24] = w[15:0] + w[31:16] == w[47:32]; y[25] = -s > 16'sd32000; y[26] = s * 3 < 16'sd300 && s * 3 > 0;
    y[27] = {a, b} - 32'd1 >= 32'hffff_fff0; y[28] = m[3] - m[4] == 16'd5; y[29] = cnt > 12'd2400; y[30] = &(a | b); y[31] = ~|(a & b);
  end
endmodule
