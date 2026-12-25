//T r1
//T r2
//T r3
//T r4
//T r5
module r1(input clk, input [7:0] a, b, input s, output reg [7:0] t, output [7:0] w, output [8:0] c, output [7:0] sum);
  function [7:0] crc8(input [7:0] p); integer j; begin crc8 = p; for (j = 0; j < 8; j = j + 1) crc8 = {crc8[6:0], 1'b0} ^ (crc8[7] ? 8'h1d : 8'h00); end endfunction
  genvar g;                                   // a ripple-carry adder
  assign c[0] = 1'b0;
  generate for (g = 0; g < 8; g = g + 1) begin : add
    assign sum[g] = a[g] ^ b[g] ^ c[g];
    assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g]));
  end endgenerate
  always @* begin t = a; if (s) t = crc8(b); end
  assign w = crc8(a);
endmodule
module r2(input clk, input [7:0] a, b, input s, output reg [7:0] t, output reg [7:0] w, output [8:0] c, output [7:0] sum);
  function [7:0] crc8(input [7:0] p); integer j; begin crc8 = p; for (j = 0; j < 8; j = j + 1) crc8 = {crc8[6:0], 1'b0} ^ (crc8[7] ? 8'h1d : 8'h00); end endfunction
  genvar g;
  assign c[0] = 1'b0;
  generate for (g = 0; g < 8; g = g + 1) begin : add
    assign sum[g] = a[g] ^ b[g] ^ c[g];
    assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g]));
  end endgenerate
  always @* begin t = a; if (s) t = crc8(b); end
  always @(posedge clk) w <= crc8(a);
endmodule
module r3(input clk, input [7:0] a, b, input s, output reg [7:0] t, output reg [7:0] w, output [8:0] c);
  function [7:0] crc8(input [7:0] p); integer j; begin crc8 = p; for (j = 0; j < 8; j = j + 1) crc8 = {crc8[6:0], 1'b0} ^ (crc8[7] ? 8'h1d : 8'h00); end endfunction
  genvar g; reg [7:0] r; always @(posedge clk) r <= a ^ t;
  assign c[0] = s;
  generate for (g = 0; g < 8; g = g + 1) begin : add
    assign c[g+1] = (r[g] & b[g]) | (c[g] & (r[g] ^ b[g]));
  end endgenerate
  always @* begin t = r; if (s) t = crc8(b); end
  always @(posedge clk) if (s) w <= crc8(a); else w <= c[8:1];
endmodule
module r4(input clk, input [7:0] a, b, input s, output reg [7:0] t, output reg [7:0] w, output [8:0] c);
  function [7:0] crc8(input [7:0] p); integer j; begin crc8 = p; for (j = 0; j < 8; j = j + 1) crc8 = {crc8[6:0], 1'b0} ^ (crc8[7] ? 8'h1d : 8'h00); end endfunction
  genvar g; assign c[0] = s;
  generate for (g = 0; g < 8; g = g + 1) begin : add assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g])); end endgenerate
  always @* begin t = c[8:1]; if (s) t = crc8(b); end
  always @* begin w = c[8:1]; if (a[0]) w = crc8(a); end
endmodule
module r5(input clk, en, input [7:0] a, b, input s, output reg [7:0] t, output reg [7:0] w, output [8:0] c, output reg [7:0] q);
  function [7:0] crc8(input [7:0] p); integer j; begin crc8 = p; for (j = 0; j < 8; j = j + 1) crc8 = {crc8[6:0], 1'b0} ^ (crc8[7] ? 8'h1d : 8'h00); end endfunction
  genvar g; assign c[0] = s; reg l; always @* if (!clk) l = en; wire gck = clk & l; always @(posedge gck) q <= a;
  generate for (g = 0; g < 8; g = g + 1) begin : add assign c[g+1] = (a[g] & b[g]) | (c[g] & (a[g] ^ b[g])); end endgenerate
  always @* begin t = a; if (c[8]) t = crc8(b); end
  always @(posedge clk) w <= crc8(a);
endmodule
