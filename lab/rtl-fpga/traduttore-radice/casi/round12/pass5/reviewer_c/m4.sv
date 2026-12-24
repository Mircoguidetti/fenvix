module m4(input clk, input [7:0] d, input en, output logic [7:0] c, output logic [7:0] s);
  // accumulator in a while
  int i;
  always_ff @(posedge clk) begin
    i = 0;
    s <= d;
    while (i < 3) begin if (en) i = i + 1; else i = i + 1; c <= c + 1; end
  end
endmodule
