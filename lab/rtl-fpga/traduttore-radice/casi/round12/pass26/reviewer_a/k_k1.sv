module k1(input clk, input en, input [7:0] a, output logic [7:0] o);
  logic dead; always_ff @(posedge en) dead <= 1'b0;
  always_ff @(posedge clk) if (en) o <= o + a;
endmodule
