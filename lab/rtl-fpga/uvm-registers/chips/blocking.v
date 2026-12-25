// registers and a memory that the chip writes with `=` at the edge: a bench that reads them right after it sees the new value,
// and the old value of the others. The names are the ones that Verilator writes in another way in its tree: two underscores,
// escaped names, generate blocks, an array of instances; and a variable of a block with the name of a register written with <=
module inner(input clk, input [7:0] d, output reg [7:0] r); reg [7:0] t; always @(posedge clk) begin t = t + d; r <= t ^ 8'h0f; end endmodule
module blocking(input clk, input rst, input [7:0] d, output reg [7:0] q, output [7:0] y, output [7:0] z);
  reg [7:0] t, held; reg [3:0] k; reg [7:0] m [0:15]; reg [7:0] a__b = 1, \esc.x = 2, \x[1] = 3, acc, sum, mix; wire [7:0] o [0:3]; genvar i;
  inner u__1(clk, d, y);
  inner arr [1:0] (clk, d ^ 8'h21, {o[1], o[0]});
  generate for (i = 0; i < 2; i = i + 1) begin : g
    reg [7:0] w, s; always @(posedge clk) begin w = w ^ d + i; s <= w; end
    inner l(clk, s, o[i + 2]);
  end endgenerate
  always @(posedge clk) begin
    t = 0; k = held[3:0];
    if (d[0]) t = d + held;
    if (rst) begin q <= 0; held <= 0; end else begin q <= t; held <= held + 1 + m[k]; end
    m[k] = d ^ held;
    a__b = rst ? 0 : a__b + d; \esc.x = rst ? 0 : a__b ^ held; \x[1] = rst ? 0 : \x[1] + 9;
    mix <= \esc.x ^ \x[1] ;
  end
  always @(posedge clk) begin : work reg [7:0] acc; acc = d ^ 8'h0f; if (d[0]) acc = acc + 8'd3; sum <= rst ? 0 : acc; end
  always @(posedge clk) if (rst) acc <= 0; else acc <= acc + d;
  assign z = sum ^ acc ^ mix ^ o[0] ^ o[1] ^ o[2] ^ o[3];
endmodule
