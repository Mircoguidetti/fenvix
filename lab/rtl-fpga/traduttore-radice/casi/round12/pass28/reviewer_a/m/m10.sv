//C clk=2
module m10(input clk, input [7:0] a, output logic [7:0] y);
 typedef enum logic [2:0] {A, B = 3, C, D} e; e s, n; always_ff @(posedge clk) s <= n; always_comb begin n = s.next(); if (a[0]) n = s.first; if (a[1]) n = e'(a[4:2]); end assign y = {s == s.last, s.num == 4, s};
endmodule
