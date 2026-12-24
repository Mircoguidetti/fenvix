// struct result with one field never given
module u4(input clk, input [7:0] a,b, output logic [7:0] q, output logic v, output logic [8:0] y);
  typedef struct packed {logic v; logic [7:0] d;} r_t;
  function automatic r_t f(input [7:0] x); f.d = x + 1; endfunction
  function automatic r_t h(input [7:0] x); r_t r; r.d = x + 1; return r; endfunction
  r_t w; assign w = f(a);
  always_ff @(posedge clk) begin q <= w.d; v <= w.v; end
  assign y = h(b);
endmodule
