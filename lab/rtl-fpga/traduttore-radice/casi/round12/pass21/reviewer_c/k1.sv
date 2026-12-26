package p66; function automatic logic [7:0] f0(input int x); return x; endfunction endpackage
module c #(parameter logic [15:0] P = 1)(output [15:0] o); assign o = P; endmodule
module ka(input clk, output [15:0] o); localparam logic [7:0] C1 = 8'hdf; c #((p66::f0(147) + C1) >> 1) k(o); endmodule
