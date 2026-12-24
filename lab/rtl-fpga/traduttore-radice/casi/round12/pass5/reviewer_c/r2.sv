module r2(input clk, input [7:0] a, output logic [7:0] y);
  typedef struct packed { logic [3:0] parity; logic [3:0] data; } word_t;
  function automatic [3:0] code(input word_t w); code = w.data ^ (w.data >> 1); endfunction
  word_t t;
  always_ff @(posedge clk) begin t.data = a[3:0] + a[7:4]; t.parity = code(t); y <= t; end
endmodule
