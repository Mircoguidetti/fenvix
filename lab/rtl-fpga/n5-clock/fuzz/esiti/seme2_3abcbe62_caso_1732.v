// accettato_DIVERSO con il convertitore del commit 3abcbe62 (stop solo con reset asincrono), seme 2 caso 1732: è prova-divisore/controesempi/cz.v
module q(input clka, input clkb, input rst, input rst_n, input a, input [3:0] x, output [7:0] o0, output [7:0] o1);
  reg [1:0] r0 = 2'd0;
  reg [1:0] r1;
  reg [3:0] r2;
  reg [1:0] r3;
  function automatic [3:0] fp(input [3:0] v); fp = v ^ 4'd5; endfunction
  reg [1:0] kg = 2'd0;
  function automatic bit fk(input bit b); kg = kg + 2'd1; fk = b; endfunction
  reg [3:0] c0, c1;
  always @* begin c0 = a ^ r0; c1 = fp(c0) + kg; end
  reg [3:0] t0;
  reg [0:0] l0_0 = 1'd1;
  reg [1:0] l0_1 = 2'd1;
  always @(posedge clkb) begin r3 <= c1; if (x[0] != 0) begin r2 <= fp(x[0]); end l0_0 = fp(x[3:2]); if (x != 0) begin l0_1 ^= (r1 + x); end r1 <= fp(x); end
  reg [3:0] t1;
  reg [1:0] l1_0 = 2'd2;
  reg [1:0] l1_1 = 2'd2;
  always @(posedge clkb) begin l1_0 = l1_0 + 2'd1; r0 <= (r0 ^ r2); l1_1 = l1_1 + 2'd1; end
  assign o0 = {6'b0, r0} ^ {4'b0, r2};
  assign o1 = {6'b0, r3} ^ {6'b0, r1};
endmodule
