module clkdiv(input logic clk, rst_n, input logic [1:0] div, output logic ck); logic [2:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c<=0; ck<=0; end else if (c >= {1'b0,div}) begin c<=0; ck<=~ck; end else c<=c+1; endmodule
module gfmux(input logic c0, c1, rst_n, sel, output logic co); logic [1:0] a, b;
  always_ff @(posedge c0 or negedge rst_n) if (!rst_n) a[0]<=1; else a[0] <= ~sel & ~b[1]; always_ff @(negedge c0 or negedge rst_n) if (!rst_n) a[1]<=1; else a[1]<=a[0];
  always_ff @(posedge c1 or negedge rst_n) if (!rst_n) b[0]<=0; else b[0] <= sel & ~a[1]; always_ff @(negedge c1 or negedge rst_n) if (!rst_n) b[1]<=0; else b[1]<=b[0];
  assign co = (c0 & a[1]) | (c1 & b[1]); endmodule
module clkmux(input logic clk, clk2, rst_n, sel, input logic [1:0] div, input logic [7:0] d, output logic [7:0] q, r); logic ck, co; clkdiv u(.clk(clk2), .rst_n, .div, .ck); gfmux m(.c0(clk), .c1(ck), .rst_n, .sel, .co);
  always_ff @(posedge co or negedge rst_n) if (!rst_n) q<=0; else q<=q+d; always_ff @(posedge clk) r <= q; endmodule
