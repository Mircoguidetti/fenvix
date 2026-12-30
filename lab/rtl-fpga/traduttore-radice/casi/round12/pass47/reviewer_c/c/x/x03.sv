module x03 (input logic clk, rst, input logic [7:0] a, output logic [3:0] st, output byte unsigned b, output shortint sh, output int cnt, output logic par, output logic [7:0] w0);
  enum logic [3:0] {I = 4'b0001, R = 4'b0010, D = 4'b0100, E = 4'b1000} s; int k; logic [7:0] w [3:0];
  always_ff @(posedge clk) if (rst) begin s <= I; b <= 0; sh <= 0; cnt <= 0; end else begin unique case (1'b1) s[0]: if (a[0]) s <= R; s[1]: s <= a[1] ? D : E; s[2]: s <= I; s[3]: s <= a == 8'hff ? I : E; endcase b <= b + a; sh <= sh - shortint'(a); cnt += int'(a) % 7; end
  assign st = s; always_comb begin k = 0; par = 0; do begin par ^= a[k]; k++; end while (k < 8); end
  function void spl(input logic [7:0] x, output logic [7:0] o [3:0]); for (int i = 0; i < 4; i++) o[i] = x << i; endfunction always_comb spl(a, w); assign w0 = w[3] | w[a[1:0]];
endmodule
