module f_noinline(input clk, input [7:0] a, b, output logic [7:0] o, output [8:0] s);
  function automatic [8:0] add(input [7:0] x, y); /*verilator no_inline_task*/ add = x + y; if (x == y) add = 9'h1ff; endfunction
  always_ff @(posedge clk) o <= 8'(add(a, b)) ^ 8'(add(b, 8'd3)); assign s = add(add(a, b)[7:0], a);
endmodule
