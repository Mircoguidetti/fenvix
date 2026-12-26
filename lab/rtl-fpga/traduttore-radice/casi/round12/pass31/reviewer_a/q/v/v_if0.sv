module z(input [7:0] a, input e, output [3:0] o); assign o = a[3:0] & {4{e}}; endmodule
module t(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  logic [3:0] w; always_comb begin w = 0; if (a[0]) if (!a[0]) w = b; end
  always @(w) y = c;
endmodule
