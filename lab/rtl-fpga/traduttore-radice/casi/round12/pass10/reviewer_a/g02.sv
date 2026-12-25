module g02(input clk, input [99:0] a, b, input [6:0] n, input c, output reg [99:0] r, output o1, output [3:0] o2, output [99:0] t2, output reg [4:0] k);
  wire [99:0] s = -a; wire [99:0] m = a * b; wire [99:0] l = ~(a << n);
  assign o1 = s[99] == c;
  assign o2 = {m[99], l[99:98], s[99] ^ m[99]};
  always @(posedge clk) begin r <= c ? (m >>> 1) : l; if (!(m[99] | s[99])) r[99:96] <= 4'd9; end
  assign t2 = {l[98:0], l[99]} ^ s;
  always @(posedge clk) case ({m[99], s[99], l[99]}) 3'd1: k <= k + 1; 3'd4: k <= k - 1; 3'd7: k <= 0; default: k <= k ^ {4'b0, l[97]}; endcase
endmodule
