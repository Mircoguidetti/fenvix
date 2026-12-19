// accettato_DIVERSO clock ['clka=4@1', 'clkb=8@3']: v2: tick attivo 0 (tick base 1): uscita o1 diversa: interprete 0x1, verilator 0x0 | v0: tick attivo 0 (tick base 1): uscita o1 diversa: interprete 0x1, verilator 0x0
module q(input clka, input clkb, input rst, input rst_n, input a, input [3:0] x, output [7:0] o0, output [7:0] o1);
  reg [1:0] r0 = 2'd3;
  reg [3:0] r1 = 4'd12;
  reg [0:0] r2;
  reg [3:0] r3;
  reg [0:0] r4;
  function automatic [3:0] fp(input [3:0] v); fp = v ^ 4'd5; endfunction
  reg [3:0] c0, c1;
  always @* begin c0 = r2 ^ a; c1 = fp(c0) + x[0]; end
  reg [3:0] t0;
  reg [0:0] l0_0 = 1'd1;
  reg [1:0] l0_1 = 2'd1;
  always @(posedge clka or negedge rst_n) if (!rst_n) begin r4 <= 1'd1; r0 <= 2'd0; l0_0 <= 1'd1; l0_1 = 2'd1; end else begin l0_0 <= fp(r2); r0 <= (x[0] ^ x[3:2]); l0_1 = (a + r2); r4 <= r4; end
  reg [3:0] t1;
  reg [3:0] l1_0 = 4'd11;
  always @(posedge clkb) begin t1 = a; if (x[3:2] != 0) begin l1_0 = (a + r1); end r2 <= (r4 ^ r3); r3 <= r0; r1 <= (r0 ^ r2); end
  assign o0 = {4'b0, r1} ^ {6'b0, r0};
  assign o1 = {4'b0, r3} ^ {7'b0, r2} ^ {7'b0, r4};
endmodule
