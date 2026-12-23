// stesso blocco, due istanze con parametro diverso
module figlio #(parameter P=0)(input a, output reg y);
  always @(*) if (P) y = ~a; else y = 1'b1;
endmodule
module al2(input clk, input a, output reg q0, output reg q1);
  wire y0, y1;
  figlio #(0) u0(.a(a), .y(y0));
  figlio #(1) u1(.a(a), .y(y1));
  always @(posedge clk) begin q0 <= y0; q1 <= y1; end
endmodule
