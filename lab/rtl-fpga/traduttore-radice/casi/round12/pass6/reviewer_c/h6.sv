module h6(input clk, input rst, output logic [7:0] y, output logic [7:0] z);
  // a pseudo-random generator: each call gives the next value
  logic [7:0] s; logic [7:0] m[2];
  function automatic [7:0] nxt(); s = {s[6:0], s[7] ^ s[5] ^ s[4] ^ s[3]}; nxt = s; endfunction
  always_ff @(posedge clk) if (rst) begin s = 8'h1; m <= '{8'd0, 8'd0}; end else m <= '{nxt(), s ^ nxt()};
  assign y = m[0], z = m[1];
endmodule
