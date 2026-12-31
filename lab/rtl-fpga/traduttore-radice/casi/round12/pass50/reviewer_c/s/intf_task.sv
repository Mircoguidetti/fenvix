interface i1 (input logic clk); logic [15:0] q; task automatic put(input logic [15:0] k); q <= k; endtask modport m (import put, input q, input clk); endinterface module im (i1.m p, input logic [15:0] d); always_ff @(posedge p.clk) p.put(d); endmodule
module intf_task (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
i1 x (clk); im u (x, d); assign y = x.q;
endmodule
