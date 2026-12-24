interface I; logic [7:0] x;
 function automatic logic [7:0] get(input logic [7:0] d); /*verilator no_inline_task*/ return x + d; endfunction
endinterface
module t(input clk, input [7:0] a, input r, output logic [7:0] y, output [7:0] z);
 I b(); assign z = b.x;
 always_ff @(posedge clk) begin if (r) b.x <= a; y <= b.get(a); end
endmodule
