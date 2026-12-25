// two different processes, columns with sub, 16-bit index arithmetic that wraps
module r02(input clk, input [3:0] r, input [15:0] k, input [7:0] d, input [1:0] we, output reg [255:0] t, output reg [255:0] u, output [7:0] a, b);
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : l always @(posedge clk) if (we[g]) t[(15 - r)*16 + g*8 +: 8] <= d ^ g; end endgenerate
  wire [15:0] p = k - 16'd8;
  always @(posedge clk) if (we[0]) u[p[7:0] +: 8] <= d; 
  assign a = u[(k[4:0] * 8) - 8 +: 8]; assign b = t[(16 * (r + 1)) - 1 -: 8];
endmodule
