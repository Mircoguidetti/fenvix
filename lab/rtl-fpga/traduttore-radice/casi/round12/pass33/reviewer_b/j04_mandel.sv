module t(input clk, start, input signed [31:0] cx, cy, output logic done, output logic [7:0] it);
  logic signed [31:0] x, y; wire signed [63:0] xx = x * x, yy = y * y, xy = x * y; wire signed [63:0] m = xx + yy; wire esc = m > (64'sd4 << 48);
  always_ff @(posedge clk) if (start) begin x <= 0; y <= 0; it <= 0; done <= 0; end else if (!done) begin if (esc || it == 255) done <= 1; else begin x <= 32'((xx - yy) >>> 24) + cx; y <= 32'(xy >>> 23) + cy; it <= it + 1; end end
endmodule
