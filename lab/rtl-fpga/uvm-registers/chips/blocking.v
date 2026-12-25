// registers and a memory that the chip writes with `=` at the edge: a bench that reads them right after it sees the new value,
// and the old value of the others
module inner(input clk, input [7:0] d, output reg [7:0] r); reg [7:0] t; always @(posedge clk) begin t = t + d; r <= t ^ 8'h0f; end endmodule
module blocking(input clk, input rst, input [7:0] d, output reg [7:0] q, output [7:0] y);
  reg [7:0] t, held; reg [3:0] k; reg [7:0] m [0:15];
  inner u(clk, d, y);
  always @(posedge clk) begin
    t = 0; k = held[3:0];
    if (d[0]) t = d + held;
    if (rst) begin q <= 0; held <= 0; end else begin q <= t; held <= held + 1 + m[k]; end
    m[k] = d ^ held;
  end
endmodule
