module f6 (input clk, input [7:0] d, input [7:0] k, output logic [7:0] z);
  // turns a byte left by one, and the second half with a key: the author has forgotten the end
  task automatic turn(input [7:0] x, key, output [7:0] y);
    y = '0;
    for (int i = 0; i < 8; i++) begin
      if (i < 4) y[i + 1] = x[i];
      else       y[i + 1] = x[i] ^ key[i];
    end
  endtask
  logic [7:0] t; always_comb turn(d, k, t);
  always_ff @(posedge clk) z <= t;
endmodule
