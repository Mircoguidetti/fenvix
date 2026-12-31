
module task_arr_out (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] p [4]; task automatic sp(input logic [15:0] x, output logic [15:0] o [4]); foreach (o[i]) o[i] = x >> (4 * i); endtask always_comb sp(d, p); assign y = p[a[1:0]];
endmodule
