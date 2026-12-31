interface ram #(parameter A = 3); logic [15:0] m [2**A]; logic [A-1:0] a; logic we; logic [15:0] d, q; endinterface module rc (ram r, input clk); always_ff @(posedge clk) begin if (r.we) r.m[r.a] <= r.d; r.q <= r.m[r.a]; end endmodule
module iface_mem (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
ram #(3) x (); rc u (x, clk); assign x.a = a, x.we = v, x.d = d, y = x.q;
endmodule
