package pa; function automatic logic [7:0] size(input int x); return x; endfunction endpackage
package pb; function automatic logic [3:0] size(input int x); return x; endfunction endpackage
module c #(parameter logic [15:0] P = 1)(output [15:0] o); assign o = P; endmodule
module kc(input clk, output [15:0] o, output [15:0] p); localparam logic [7:0] C1 = 8'hdf; c #((pa::size(147) + C1) >> 1) k(o); assign p = pb::size(3); endmodule
module kd(input clk, output [15:0] o, output [15:0] p); localparam logic [7:0] C1 = 8'hdf; c #(pa::size(147) + C1) k(o); assign p = pb::size(3); endmodule
