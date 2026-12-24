interface I; logic [7:0] x; logic [7:0] w;
 function automatic logic [7:0] get(input logic [7:0] d); /*verilator no_inline_task*/ return x + d; endfunction
endinterface
module t(input clk, input [7:0] a, input r, output logic [7:0] y, output [7:0] z);
 I b(); assign z = b.x;
 always_ff @(posedge clk) begin b.x[3:0] <= a[3:0]; y <= b.get(a); end
 always_ff @(posedge clk) begin b.x[7:4] <= a[7:4]; end
endmodule
