interface ie; logic [15:0] q; endinterface module m3 (ie p, input logic [15:0] d); assign p.q = d; endmodule
module if_arr_inst (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
ie u [3:0] (); m3 m [3:0] (.p(u), .d({d, e, d, e})); assign y = u[0].q ^ u[3].q;
endmodule
