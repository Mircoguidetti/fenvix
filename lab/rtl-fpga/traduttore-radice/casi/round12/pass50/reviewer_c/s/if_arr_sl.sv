interface id; logic [15:0] q; endinterface module m2 (id p [2], input logic [15:0] d); assign p[0].q = d, p[1].q = ~d; endmodule
module if_arr_sl (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
id u [4] (); m2 m0 (u[0:1], d); m2 m1 (u[2:3], e); assign y = u[0].q ^ u[3].q;
endmodule
