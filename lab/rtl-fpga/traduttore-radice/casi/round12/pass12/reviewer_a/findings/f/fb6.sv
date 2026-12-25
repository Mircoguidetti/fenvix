module fb6(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] z);
 function automatic void f(input logic [7:0] x, output logic [7:0] r, input int k = 2); r = x + k; endfunction
 task t(inout [7:0] r); r = r ^ 8'h3; endtask
 always_comb begin f(a, y); t(y); end logic [7:0] q; always_ff @(posedge clk) begin f(.x(q), .r(q), .k(3)); t(q); z <= q; end
endmodule
