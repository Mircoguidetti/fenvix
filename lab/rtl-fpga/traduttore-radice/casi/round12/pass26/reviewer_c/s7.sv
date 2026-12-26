module s7(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
function automatic logic [7:0] g(input logic [7:0] x); return en ? x : ~x; endfunction
always_ff @(posedge clk) q <= g(a);
task t; r <= en ? a : r; endtask
always_ff @(negedge clk) t;
endmodule
