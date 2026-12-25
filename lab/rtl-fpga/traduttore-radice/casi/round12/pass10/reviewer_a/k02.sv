// logic loops broken bitwise, priority chains, latches with enable from another module
module k02(input clk, rst_n, input [7:0] r, input [2:0] s, input en, output [7:0] g, output reg [7:0] lt, output [3:0] cy, output reg [3:0] cn);
  wire [8:0] c; assign c[0] = en; genvar i; generate for (i = 0; i < 8; i = i + 1) begin : b assign g[i] = r[i] & c[i]; assign c[i+1] = c[i] & ~r[i]; end endgenerate
  always_latch if (!clk && s[0]) lt <= r ^ {8{s[1]}};
  assign cy = c[8:5] ^ lt[3:0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) cn <= '0; else unique if (s == 1) cn <= cn + 1; else if (s == 2) cn <= cn - 1; else if (|lt) cn <= ~cn;
endmodule
