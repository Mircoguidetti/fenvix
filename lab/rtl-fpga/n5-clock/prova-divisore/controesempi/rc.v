// Revisione gstack del codice, giro 8 (caso 110 della sua prova a caso): r2 senza valore iniziale, reset asincrono attivo basso, tiene se stesso
module q(input clka, input clkb, input rst, input rst_n, input a, input [3:0] x, output [7:0] o0, output [7:0] o1);
  reg [3:0] r0 = 4'd14;
  reg [7:0] r1 = 8'd168;
  reg [3:0] r2;
  reg [1:0] r3 = 2'd1;
  reg [2:0] r4 = 3'd2;
  function automatic [3:0] fp(input [3:0] v, input [3:0] u); fp = (v << 1) ^ u; endfunction
  always @(negedge clka or negedge rst_n) if (!rst_n) begin r4 <= 3'd5; r2 <= 4'd13; end else begin if (x[0]) r4 <= {r1, r1}; else if (x[1]) r4 <= r4 + 1'b1; r2 <= r2; end
  always @(posedge clkb or negedge rst_n) if (!rst_n) begin r0 <= 4'd0; r3 <= 2'd0; end else begin r3 <= r3; case (r0) 0: r0 <= (a ^ x[1:0]); 1: r0 <= r0 + 1'b1; default: r0 <= (r3 ^ r1); endcase end
  always @(posedge clka or negedge rst_n) if (!rst_n) begin r1 <= 8'd242; end else begin r1 <= (x + r3); end
  assign o0 = 8'(r0) ^ 8'(r2);
  assign o1 = 8'(r1) ^ 8'(r4) ^ 8'(r3);
endmodule
