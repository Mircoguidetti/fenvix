//C clk=2
module e1(input clk, input [15:0] v, output logic [4:0] n);
  // number of significant bits: position of the highest one, plus one
  function automatic [4:0] width_of(input [15:0] x);
    width_of = 0;
    for (int i = 0; i < 16; i++) if (x[i]) width_of = 5'(i + 1);
  endfunction
  always_ff @(posedge clk) n <= width_of(v);
endmodule
