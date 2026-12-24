interface I; logic [7:0] x;
 function void set(input logic [7:0] a); /*verilator no_inline_task*/ x = a + 8'd1; endfunction
endinterface
module t(input clk, input [7:0] a, output logic [7:0] y, output [7:0] z);
 I b();
 assign z = b.x ^ 8'h3c;
 always_comb begin b.set(a); y = b.x; end
endmodule
